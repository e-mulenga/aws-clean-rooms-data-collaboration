############################################
# AWS Clean Rooms (Ireland).
# aws provider : collaboration and this account's membership.
# awscc provider: configured tables with analysis rules and table associations (the aws provider has no resources for
#                 analysis rules or associations).
# Every contributed table carries an AGGREGATION analysis rule: members run aggregate queries, a join to the other
# member's table is required, and an output row is returned only when at least minimum_aggregation_count distinct
# identities stand behind it. Row-level data never leaves.
############################################

locals {
  collaboration_id = var.create_collaboration ? aws_cleanrooms_collaboration.this[0].id : var.collaboration_id
  tag_list         = [for k, v in var.tags : { key = k, value = v }]
}

resource "aws_cleanrooms_collaboration" "this" {
  count = var.create_collaboration ? 1 : 0

  name                     = var.collaboration_name
  description              = var.collaboration_description
  creator_display_name     = var.creator_display_name
  creator_member_abilities = var.creator_abilities
  query_log_status         = var.query_log_status
  analytics_engine         = var.analytics_engine

  dynamic "member" {
    for_each = var.invited_members

    content {
      account_id       = member.value.account_id
      display_name     = member.value.display_name
      member_abilities = member.value.abilities
    }
  }
}

resource "aws_cleanrooms_membership" "this" {
  collaboration_id = local.collaboration_id
  query_log_status = var.query_log_status

  default_result_configuration {
    role_arn = var.results_role_arn

    output_configuration {
      s3 {
        bucket        = var.results_bucket
        result_format = var.result_format
        key_prefix    = var.results_prefix
      }
    }
  }
}

# Query log group: created here so the audit trail has a fixed retention. Confirm the name against the console on first
# use (runbooks/operations.md acceptance checklist).
resource "aws_cloudwatch_log_group" "query_logs" {
  count = var.query_log_status == "ENABLED" ? 1 : 0

  name              = "/aws/cleanrooms/${aws_cleanrooms_membership.this.id}"
  retention_in_days = var.query_log_retention_days
}

resource "awscc_cleanrooms_configured_table" "this" {
  for_each = var.datasets

  name            = "${var.name_prefix}-${replace(each.key, "_", "-")}"
  description     = each.value.description
  analysis_method = "DIRECT_QUERY"
  allowed_columns = each.value.allowed_columns

  table_reference = {
    glue = {
      database_name = var.database_name
      table_name    = var.table_names[each.key]
    }
  }

  analysis_rules = [{
    type = "AGGREGATION"
    policy = {
      v1 = {
        aggregation = {
          aggregate_columns      = [for a in each.value.aggregate_columns : { column_names = a.column_names, function = a.function }]
          allowed_join_operators = ["AND"]
          dimension_columns      = each.value.dimension_columns
          join_columns           = each.value.join_columns
          join_required          = "QUERY_RUNNER"
          scalar_functions       = each.value.scalar_functions
          output_constraints = [{
            column_name = each.value.output_constraint_column
            minimum     = var.minimum_aggregation_count
            type        = "COUNT_DISTINCT"
          }]
        }
      }
    }
  }]

  tags = local.tag_list
}

resource "awscc_cleanrooms_configured_table_association" "this" {
  for_each = var.datasets

  name                        = each.key
  description                 = each.value.description
  membership_identifier       = aws_cleanrooms_membership.this.id
  configured_table_identifier = awscc_cleanrooms_configured_table.this[each.key].configured_table_identifier
  role_arn                    = var.table_read_role_arn

  configured_table_association_analysis_rules = length(var.allowed_result_receivers) == 0 ? null : [{
    type = "AGGREGATION"
    policy = {
      v1 = {
        aggregation = {
          allowed_result_receivers = var.allowed_result_receivers
        }
      }
    }
  }]

  tags = local.tag_list
}
