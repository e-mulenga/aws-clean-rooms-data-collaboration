locals {
  # Defaults applied once so every module sees complete dataset objects.
  datasets = {
    for k, d in var.datasets : k => merge(d, {
      s3_prefix                = coalesce(d.s3_prefix, "datasets/${k}/")
      allowed_columns          = coalesce(d.allowed_columns, [for c in d.columns : c.name])
      output_constraint_column = coalesce(d.output_constraint_column, d.join_columns[0])
    })
  }

  database_name  = replace("${var.workload_name}_${var.environment}", "-", "_")
  results_prefix = "cleanrooms/"

  # Validation queries the data owner runs in Athena before a file enters the room.
  validation_queries = merge(flatten([
    for k, d in local.datasets : [{
      "${k}-row-count" = {
        description = "Rows in ${k}."
        sql         = "SELECT COUNT(*) AS row_count FROM ${local.database_name}.${k}"
      }
      "${k}-null-identifiers" = {
        description = "Rows in ${k} with an empty join identifier. Must be 0."
        sql         = "SELECT COUNT(*) AS null_identifiers FROM ${local.database_name}.${k} WHERE ${join(" OR ", [for c in d.join_columns : "${c} IS NULL OR ${c} = ''"])}"
      }
      "${k}-distinct-identifiers" = {
        description = "Distinct identities in ${k}. Must exceed the minimum aggregation count for queries to return rows."
        sql         = "SELECT COUNT(DISTINCT ${d.join_columns[0]}) AS distinct_identifiers FROM ${local.database_name}.${k}"
      }
    }]
  ])...)
}

module "data_lake" {
  source    = "./modules/data-lake"
  providers = { aws = aws.ireland }

  name_prefix            = local.name_prefix
  account_id             = local.account_id
  region                 = var.ireland_region
  noncurrent_expiry_days = var.data_noncurrent_expiry_days
  results_expiry_days    = var.results_expiry_days
  force_destroy          = var.force_destroy
}

module "glue" {
  source    = "./modules/glue"
  providers = { aws = aws.ireland }

  database_name = local.database_name
  bucket_name   = module.data_lake.data_bucket_name

  datasets = {
    for k, d in local.datasets : k => {
      description       = d.description
      s3_prefix         = d.s3_prefix
      skip_header_lines = d.skip_header_lines
      columns           = d.columns
    }
  }
}

module "access" {
  source    = "./modules/access"
  providers = { aws = aws.ireland }

  name_prefix        = local.name_prefix
  account_id         = local.account_id
  region             = var.ireland_region
  data_bucket_arn    = module.data_lake.data_bucket_arn
  results_bucket_arn = module.data_lake.results_bucket_arn
  results_prefix     = local.results_prefix
  database_name      = module.glue.database_name
  table_names        = values(module.glue.table_names)
  lake_formation     = var.enable_lake_formation
}

module "lakeformation" {
  count     = var.enable_lake_formation ? 1 : 0
  source    = "./modules/lakeformation"
  providers = { aws = aws.ireland }

  database_name          = module.glue.database_name
  table_names            = module.glue.table_names
  bucket_arn             = module.data_lake.data_bucket_arn
  clean_rooms_role_arn   = module.access.table_read_role_arn
  classification_tag_key = var.classification_tag_key
  catalog_id             = data.aws_caller_identity.current.account_id
}

module "athena" {
  source    = "./modules/athena"
  providers = { aws = aws.ireland }

  name_prefix          = local.name_prefix
  database_name        = module.glue.database_name
  results_bucket       = module.data_lake.results_bucket_name
  bytes_scanned_cutoff = var.athena_bytes_scanned_cutoff
  named_queries        = local.validation_queries
  force_destroy        = var.force_destroy

  depends_on = [module.glue]
}

module "cleanrooms" {
  source = "./modules/cleanrooms"
  providers = {
    aws   = aws.ireland
    awscc = awscc.ireland
  }

  name_prefix               = local.name_prefix
  create_collaboration      = var.create_collaboration
  collaboration_id          = var.collaboration_id
  collaboration_name        = var.collaboration_name
  collaboration_description = var.collaboration_description
  creator_display_name      = var.creator_display_name
  creator_abilities         = var.creator_abilities
  invited_members           = var.invited_members
  analytics_engine          = var.analytics_engine
  query_log_status          = var.query_log_status
  query_log_retention_days  = var.query_log_retention_days
  result_format             = var.result_format
  results_bucket            = module.data_lake.results_bucket_name
  results_prefix            = local.results_prefix
  results_role_arn          = module.access.results_role_arn
  table_read_role_arn       = module.access.table_read_role_arn
  database_name             = module.glue.database_name
  table_names               = module.glue.table_names
  datasets                  = local.datasets
  minimum_aggregation_count = var.minimum_aggregation_count
  allowed_result_receivers  = var.allowed_result_receivers
  tags                      = local.default_tags

  # The read role needs its Lake Formation grants and the tables must exist before an association is created.
  depends_on = [module.lakeformation, module.glue, terraform_data.landing_zone_contract]
}

# ---- Monitoring in eu-west-1: an alarm or event can only notify a topic in its own Region ----
module "monitoring" {
  count     = var.enable_alarms ? 1 : 0
  source    = "./modules/monitoring"
  providers = { aws = aws.ireland }

  name_prefix  = local.name_prefix
  create_topic = true
  alert_email  = var.alert_email
  alarms       = {}

  log_queries = var.query_log_status == "ENABLED" ? {
    recent-protected-queries = {
      log_group_names = [module.cleanrooms.query_log_group]
      query           = "fields @timestamp, @message | sort @timestamp desc | limit 100"
    }
  } : {}

  dashboard_widgets = [
    {
      type = "metric", x = 0, y = 0, width = 12, height = 6
      properties = {
        region  = var.ireland_region, title = "Athena data processed (bytes)", view = "timeSeries", period = 3600, stat = "Sum"
        metrics = [["AWS/Athena", "ProcessedBytes", "WorkGroup", module.athena.workgroup_name]]
      }
    },
  ]
}

# Failed validation queries notify the Ireland topic.
resource "aws_cloudwatch_event_rule" "athena_failed" {
  count    = var.enable_alarms ? 1 : 0
  provider = aws.ireland

  name        = "${local.name_prefix}-athena-query-failed"
  description = "An Athena validation query failed in the workgroup."

  event_pattern = jsonencode({
    source        = ["aws.athena"]
    "detail-type" = ["Athena Query State Change"]
    detail = {
      currentState  = ["FAILED"]
      workgroupName = [module.athena.workgroup_name]
    }
  })
}

resource "aws_cloudwatch_event_target" "athena_failed" {
  count    = var.enable_alarms ? 1 : 0
  provider = aws.ireland

  rule = aws_cloudwatch_event_rule.athena_failed[0].name
  arn  = module.monitoring[0].topic_arn
}

data "aws_iam_policy_document" "topic_events" {
  count    = var.enable_alarms ? 1 : 0
  provider = aws.ireland

  statement {
    sid       = "AllowEventBridgePublish"
    actions   = ["sns:Publish"]
    resources = [module.monitoring[0].topic_arn]

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_cloudwatch_event_rule.athena_failed[0].arn]
    }
  }
}

resource "aws_sns_topic_policy" "events" {
  count    = var.enable_alarms ? 1 : 0
  provider = aws.ireland

  arn    = module.monitoring[0].topic_arn
  policy = data.aws_iam_policy_document.topic_events[0].json
}

# ---- GitHub Actions OIDC deployment roles (the OIDC provider is a Landing Zone resource) ----
module "iam" {
  count  = var.github_repository == "" ? 0 : 1
  source = "./modules/iam"

  name_prefix       = local.name_prefix
  oidc_provider_arn = local.github_oidc_provider_arn
  github_repository = var.github_repository
  environment       = var.environment
  state_bucket      = var.landing_zone_state_bucket
  state_key_prefix  = "aws-clean-rooms-data-collaboration/"
}
