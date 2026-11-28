############################################
# Lake Formation (Ireland): the access layer between the Glue tables and Clean Rooms.
# The dataset bucket is registered with the service-linked role, every table is labelled with a classification LF tag,
# and the Clean Rooms role receives only DESCRIBE on the database and SELECT on the tables.
# Not created here (account level, not workload level): the Lake Formation administrators and the default permission
# model. The identity that runs this stack must be a Lake Formation administrator in eu-west-1 (runbooks/operations.md).
############################################

data "aws_caller_identity" "current" {}

resource "aws_lakeformation_lf_tag" "classification" {
  catalog_id = coalesce(var.catalog_id, data.aws_caller_identity.current.account_id)
  key        = var.classification_tag_key
  values     = ["pseudonymised", "aggregate-only", "public"]
}

resource "aws_lakeformation_permissions" "database" {
  principal   = var.clean_rooms_role_arn
  permissions = ["DESCRIBE"]

  database {
    name = var.database_name
  }
}
