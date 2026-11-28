# ---- Identity ----
variable "workload_name" {
  description = "Short workload name used in resource names."
  type        = string
  default     = "clean-rooms"
}

variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test or prod."
  }
}

variable "owner" {
  description = "Owner tag."
  type        = string
}

variable "cost_center" {
  description = "Cost centre tag."
  type        = string
}

# ---- Regions ----
variable "primary_region" {
  description = "Primary region. Only the Landing Zone remote state is read from here."
  type        = string
  default     = "af-south-1"

  validation {
    condition     = var.primary_region == "af-south-1"
    error_message = "Only af-south-1 is approved as the primary region."
  }
}

variable "ireland_region" {
  description = "Ireland: where AWS Clean Rooms, the data catalog, Lake Formation and Athena run (Clean Rooms is not offered in af-south-1). Used through the ireland provider alias."
  type        = string
  default     = "eu-west-1"

  validation {
    condition     = var.ireland_region == "eu-west-1"
    error_message = "Only eu-west-1 is approved as the Ireland region."
  }
}

# ---- Collaboration ----
variable "create_collaboration" {
  description = "true = this account creates the collaboration (and joins it). false = this account was invited: set collaboration_id and the stack only creates its own membership and data."
  type        = bool
  default     = true
}

variable "collaboration_id" {
  description = "ID of the collaboration to join when create_collaboration = false."
  type        = string
  default     = ""

  validation {
    condition     = var.collaboration_id == "" || can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.collaboration_id))
    error_message = "collaboration_id must be a UUID."
  }
}

variable "collaboration_name" {
  description = "Collaboration name (names need not be unique)."
  type        = string
  default     = "retail-media-measurement"
}

variable "collaboration_description" {
  description = "What the collaboration is for. Shown to every invited member."
  type        = string
  default     = "Privacy-preserving measurement of campaign reach and purchase overlap between a retailer and a media partner. Only aggregates above the agreed minimum leave the room."
}

variable "creator_display_name" {
  description = "Display name of this account as collaboration creator."
  type        = string
  default     = "Retailer"
}

variable "creator_abilities" {
  description = "What the creator may do: CAN_QUERY, CAN_RECEIVE_RESULTS, CAN_RUN_JOB."
  type        = list(string)
  default     = ["CAN_QUERY", "CAN_RECEIVE_RESULTS"]

  validation {
    condition     = alltrue([for a in var.creator_abilities : contains(["CAN_QUERY", "CAN_RECEIVE_RESULTS", "CAN_RUN_JOB"], a)])
    error_message = "Abilities must be CAN_QUERY, CAN_RECEIVE_RESULTS or CAN_RUN_JOB."
  }
}

variable "invited_members" {
  description = "Other organisations invited when this account creates the collaboration, keyed by a short name. The invited account accepts by creating its own membership (this repository with create_collaboration = false)."
  type = map(object({
    account_id   = string
    display_name = string
    abilities    = list(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for m in values(var.invited_members) : can(regex("^[0-9]{12}$", m.account_id))])
    error_message = "Each invited member needs a 12 digit account_id."
  }
}

variable "analytics_engine" {
  description = "Collaboration analytics engine."
  type        = string
  default     = "SPARK"

  validation {
    condition     = contains(["SPARK", "CLEAN_ROOMS_SQL"], var.analytics_engine)
    error_message = "analytics_engine must be SPARK or CLEAN_ROOMS_SQL."
  }
}

variable "query_log_status" {
  description = "ENABLED keeps a log of every protected query in CloudWatch Logs (the audit trail). Leave ENABLED."
  type        = string
  default     = "ENABLED"

  validation {
    condition     = contains(["ENABLED", "DISABLED"], var.query_log_status)
    error_message = "query_log_status must be ENABLED or DISABLED."
  }
}

variable "result_format" {
  description = "Format of query results written to this account's results bucket."
  type        = string
  default     = "CSV"

  validation {
    condition     = contains(["CSV", "PARQUET"], var.result_format)
    error_message = "result_format must be CSV or PARQUET."
  }
}

# ---- Datasets this account contributes ----
variable "datasets" {
  description = <<-EOT
    Datasets this account puts into the collaboration, keyed by table name. Each becomes a Glue table over
    s3://<data bucket>/<s3_prefix>, a Lake Formation grant, a Clean Rooms configured table with an AGGREGATION analysis rule
    and an association to this account's membership. Identifier columns MUST already be pseudonymised
    (scripts/pseudonymise.py) before the files are uploaded.
  EOT
  type = map(object({
    description       = string
    s3_prefix         = optional(string)
    skip_header_lines = optional(number, 1)
    columns           = list(object({ name = string, type = string }))
    allowed_columns   = optional(list(string))
    join_columns      = list(string)
    dimension_columns = optional(list(string), [])
    aggregate_columns = list(object({ function = string, column_names = list(string) }))
    scalar_functions  = optional(list(string), ["CAST", "COALESCE", "ROUND", "TRUNC", "EXTRACT"])
    # Column that must have at least minimum_aggregation_count distinct values in every output row.
    output_constraint_column = optional(string)
  }))

  validation {
    condition     = length(var.datasets) > 0
    error_message = "Define at least one dataset."
  }

  validation {
    condition = alltrue([
      for k, d in var.datasets : can(regex("^[a-z][a-z0-9_]{0,63}$", k)) &&
      length(d.columns) > 0 &&
      alltrue([for c in d.columns : can(regex("^[a-z][a-z0-9_]{0,63}$", c.name))])
    ])
    error_message = "Dataset and column names must be lower case letters, digits and underscores, starting with a letter."
  }

  validation {
    condition = alltrue([
      for k, d in var.datasets : alltrue([
        for c in d.columns : contains(["string", "int", "bigint", "double", "boolean", "date", "timestamp"], c.type)
      ])
    ])
    error_message = "Column types must be string, int, bigint, double, boolean, date or timestamp."
  }

  validation {
    condition = alltrue([
      for k, d in var.datasets : alltrue([
        for c in concat(d.join_columns, d.dimension_columns, flatten([for a in d.aggregate_columns : a.column_names])) :
        contains([for x in d.columns : x.name], c)
      ])
    ])
    error_message = "join_columns, dimension_columns and aggregate column names must all be columns of the dataset."
  }

  validation {
    condition = alltrue([
      for k, d in var.datasets : alltrue([
        for a in d.aggregate_columns : contains(["SUM", "SUM_DISTINCT", "COUNT", "COUNT_DISTINCT", "AVG"], a.function)
      ])
    ])
    error_message = "Aggregate functions must be SUM, SUM_DISTINCT, COUNT, COUNT_DISTINCT or AVG."
  }

  validation {
    condition = alltrue([
      for k, d in var.datasets :
      length(d.join_columns) > 0 && length(d.aggregate_columns) > 0
    ])
    error_message = "Each dataset needs at least one join column and one aggregate column."
  }
}

variable "minimum_aggregation_count" {
  description = "Minimum distinct identities behind every output row. Rows below it are never returned, which stops a query isolating a handful of people. Agree the value with every member."
  type        = number
  default     = 10

  validation {
    condition     = var.minimum_aggregation_count >= 2
    error_message = "minimum_aggregation_count must be at least 2."
  }
}

# ---- Data lake ----
variable "enable_lake_formation" {
  description = "Register the data location with Lake Formation and grant the Clean Rooms role SELECT on the tables. Turn off only if the account does not use Lake Formation permissions."
  type        = bool
  default     = true
}

variable "classification_tag_key" {
  description = "Lake Formation tag key used to label tables (value pseudonymised)."
  type        = string
  default     = "Classification"
}

variable "data_noncurrent_expiry_days" {
  description = "Days old versions of dataset files are kept."
  type        = number
  default     = 30
}

variable "results_expiry_days" {
  description = "Days query results and Athena results are kept."
  type        = number
  default     = 30
}

# ---- Athena (local validation of your own data before it enters the room) ----
variable "athena_bytes_scanned_cutoff" {
  description = "Per-query scan limit of the Athena workgroup in bytes (minimum 10485760). The main Athena cost guard."
  type        = number
  default     = 1073741824

  validation {
    condition     = var.athena_bytes_scanned_cutoff >= 10485760
    error_message = "athena_bytes_scanned_cutoff must be at least 10485760."
  }
}

# ---- Operations ----
variable "query_log_retention_days" {
  description = "Retention of the Clean Rooms query log group (an audit record: keep at least a year). Valid CloudWatch values only."
  type        = number
  default     = 365
}

variable "enable_alarms" {
  description = "Create the Ireland alert topic, alarms, event rule and dashboard."
  type        = bool
  default     = true
}

variable "alert_email" {
  description = "E-mail subscribed to the Ireland alert topic. The Landing Zone topic is in af-south-1 and an alarm can only notify a topic in its own Region. Empty = topic without a subscriber."
  type        = string
  default     = ""
}

variable "github_repository" {
  description = "GitHub repository (owner/name) that may deploy through OIDC. Empty = do not create the deployment roles."
  type        = string
  default     = ""
}

variable "force_destroy" {
  description = "Allow Terraform to empty and delete the data and results buckets. Keep false outside dev."
  type        = bool
  default     = false
}

variable "allowed_result_receivers" {
  description = "Account IDs allowed to receive query results from this account's tables. Empty = every member with the CAN_RECEIVE_RESULTS ability."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for a in var.allowed_result_receivers : can(regex("^[0-9]{12}$", a))])
    error_message = "Each receiver must be a 12 digit account ID."
  }
}
