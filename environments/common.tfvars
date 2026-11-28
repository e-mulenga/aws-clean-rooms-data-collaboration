# ============================================================
# Shared posture: applied to dev, test AND prod by scripts/tf.sh.
# Only identity (names, Landing Zone state location) differs per environment.
# Cost rule: Clean Rooms bills per query compute (CRPU hours, 1 CRPU minimum per query), S3 and Glue per use, Athena per
# TB scanned. Guards: aggregation rules, Athena scan limit, short result retention, no crawlers, no always-on compute.
# ============================================================

primary_region = "af-south-1"
ireland_region = "eu-west-1"

# Collaboration
create_collaboration      = true
collaboration_name        = "retail-media-measurement"
creator_display_name      = "Retailer"
creator_abilities         = ["CAN_QUERY", "CAN_RECEIVE_RESULTS"]
analytics_engine          = "SPARK"
query_log_status          = "ENABLED"
result_format             = "CSV"
minimum_aggregation_count = 10

# Data lake
enable_lake_formation       = true
data_noncurrent_expiry_days = 30
results_expiry_days         = 30
force_destroy               = false

# Athena validation guard (1 GiB per query)
athena_bytes_scanned_cutoff = 1073741824

# Operations
query_log_retention_days = 365
enable_alarms            = true

# Datasets this account contributes. Identifier columns are pseudonymised before upload (scripts/pseudonymise.py).
datasets = {
  retail_purchases = {
    description = "Pseudonymised retail purchases, one row per order line."
    columns = [
      { name = "customer_hash", type = "string" },
      { name = "order_date", type = "date" },
      { name = "product_category", type = "string" },
      { name = "province", type = "string" },
      { name = "order_value", type = "double" },
    ]
    join_columns      = ["customer_hash"]
    dimension_columns = ["product_category", "province", "order_date"]
    aggregate_columns = [
      { function = "COUNT_DISTINCT", column_names = ["customer_hash"] },
      { function = "SUM", column_names = ["order_value"] },
      { function = "COUNT", column_names = ["order_value"] },
    ]
    output_constraint_column = "customer_hash"
  }
}
