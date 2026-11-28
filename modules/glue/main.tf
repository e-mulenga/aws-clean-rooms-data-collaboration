############################################
# Glue Data Catalog (Ireland): one database and one explicit table per dataset over CSV files in the dataset bucket.
# Tables are declared, not crawled, so the schema is reviewed in a pull request and a crawler (billed per DPU hour)
# is not needed. Clean Rooms reads the schema from here.
############################################

resource "aws_glue_catalog_database" "this" {
  name        = var.database_name
  description = "Pseudonymised datasets contributed to the Clean Rooms collaboration."
}

resource "aws_glue_catalog_table" "this" {
  for_each = var.datasets

  name          = each.key
  database_name = aws_glue_catalog_database.this.name
  description   = each.value.description
  table_type    = "EXTERNAL_TABLE"

  parameters = {
    EXTERNAL                 = "TRUE"
    classification           = "csv"
    "skip.header.line.count" = tostring(each.value.skip_header_lines)
  }

  storage_descriptor {
    location      = "s3://${var.bucket_name}/${each.value.s3_prefix}"
    input_format  = "org.apache.hadoop.mapred.TextInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat"

    ser_de_info {
      name                  = each.key
      serialization_library = "org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe"

      parameters = {
        "field.delim"          = ","
        "serialization.format" = ","
      }
    }

    dynamic "columns" {
      for_each = each.value.columns

      content {
        name = columns.value.name
        type = columns.value.type
      }
    }
  }
}
