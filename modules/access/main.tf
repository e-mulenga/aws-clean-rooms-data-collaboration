############################################
# Roles Clean Rooms assumes (Ireland). Both trust only the Clean Rooms service, only for memberships of THIS account
# (confused-deputy protection).
# - table read role: used by each table association to read the Glue tables and the dataset files.
# - results role: used by the membership to write query results to the results bucket.
############################################

data "aws_partition" "current" {}

locals {
  partition     = data.aws_partition.current.partition
  membership_re = "arn:${local.partition}:cleanrooms:${var.region}:${var.account_id}:membership/*"
  catalog_arn   = "arn:${local.partition}:glue:${var.region}:${var.account_id}:catalog"
  db_arn        = "arn:${local.partition}:glue:${var.region}:${var.account_id}:database/${var.database_name}"
  table_arns    = [for t in var.table_names : "arn:${local.partition}:glue:${var.region}:${var.account_id}:table/${var.database_name}/${t}"]
}

data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["cleanrooms.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [var.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = [local.membership_re]
    }
  }
}

# ---- Table read role ----
resource "aws_iam_role" "table_read" {
  name               = "${var.name_prefix}-table-read"
  description        = "Clean Rooms reads the contributed Glue tables with this role."
  assume_role_policy = data.aws_iam_policy_document.trust.json
}

data "aws_iam_policy_document" "table_read" {
  statement {
    sid       = "GlueMetadata"
    actions   = ["glue:GetDatabase", "glue:GetDatabases", "glue:GetTable", "glue:GetTables", "glue:GetPartition", "glue:GetPartitions", "glue:GetPartitionIndexes", "glue:BatchGetPartition"]
    resources = concat([local.catalog_arn, local.db_arn], local.table_arns)
  }

  statement {
    sid       = "ReadDatasetFiles"
    actions   = ["s3:GetObject"]
    resources = ["${var.data_bucket_arn}/*"]
  }

  statement {
    sid       = "ListDatasetBucket"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = [var.data_bucket_arn]
  }

  dynamic "statement" {
    for_each = var.lake_formation ? [1] : []

    content {
      sid       = "LakeFormationDataAccess"
      actions   = ["lakeformation:GetDataAccess"]
      resources = ["*"]
    }
  }
}

resource "aws_iam_role_policy" "table_read" {
  name   = "read-contributed-tables"
  role   = aws_iam_role.table_read.id
  policy = data.aws_iam_policy_document.table_read.json
}

# ---- Results role ----
resource "aws_iam_role" "results" {
  name               = "${var.name_prefix}-results-write"
  description        = "Clean Rooms writes query results with this role."
  assume_role_policy = data.aws_iam_policy_document.trust.json
}

data "aws_iam_policy_document" "results" {
  statement {
    sid       = "WriteResults"
    actions   = ["s3:PutObject"]
    resources = ["${var.results_bucket_arn}/${var.results_prefix}*"]
  }

  statement {
    sid       = "ResultsBucket"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = [var.results_bucket_arn]
  }
}

resource "aws_iam_role_policy" "results" {
  name   = "write-results"
  role   = aws_iam_role.results.id
  policy = data.aws_iam_policy_document.results.json
}
