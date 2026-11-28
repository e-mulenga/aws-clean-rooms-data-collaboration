############################################
# Athena (Ireland): a workgroup in which the data owner validates their own pseudonymised files BEFORE they enter the
# room (row counts, null identifiers, duplicate rows). It is not how collaborators query each other's data: that is
# Clean Rooms. Cost guard: the per-query scan limit, enforced for every client.
############################################

resource "aws_athena_workgroup" "this" {
  name          = "${var.name_prefix}-validate"
  description   = "Validation of pseudonymised datasets before they join the Clean Rooms collaboration."
  force_destroy = var.force_destroy

  configuration {
    enforce_workgroup_configuration    = true
    publish_cloudwatch_metrics_enabled = true
    bytes_scanned_cutoff_per_query     = var.bytes_scanned_cutoff

    engine_version {
      selected_engine_version = "AUTO"
    }

    result_configuration {
      output_location = "s3://${var.results_bucket}/athena/"

      encryption_configuration {
        encryption_option = "SSE_S3"
      }
    }
  }
}

resource "aws_athena_named_query" "this" {
  for_each = var.named_queries

  name        = each.key
  description = each.value.description
  workgroup   = aws_athena_workgroup.this.id
  database    = var.database_name
  query       = each.value.sql
}
