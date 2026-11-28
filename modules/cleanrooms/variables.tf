variable "name_prefix" {
  type        = string
  description = "Resource name prefix."
}

variable "create_collaboration" {
  type        = bool
  description = "Create the collaboration (true) or join an existing one (false)."
}

variable "collaboration_id" {
  type        = string
  default     = ""
  description = "Collaboration to join when create_collaboration is false."
}

variable "collaboration_name" {
  type        = string
  description = "Collaboration name."
}

variable "collaboration_description" {
  type        = string
  description = "Collaboration description."
}

variable "creator_display_name" {
  type        = string
  description = "Display name of the creator."
}

variable "creator_abilities" {
  type        = list(string)
  description = "Creator abilities."
}

variable "invited_members" {
  type = map(object({
    account_id   = string
    display_name = string
    abilities    = list(string)
  }))
  default     = {}
  description = "Members invited at creation."
}

variable "analytics_engine" {
  type        = string
  description = "SPARK or CLEAN_ROOMS_SQL."
}

variable "query_log_status" {
  type        = string
  description = "ENABLED or DISABLED."
}

variable "query_log_retention_days" {
  type        = number
  description = "Retention of the query log group."
}

variable "result_format" {
  type        = string
  description = "CSV or PARQUET."
}

variable "results_bucket" {
  type        = string
  description = "Results bucket name."
}

variable "results_prefix" {
  type        = string
  default     = "cleanrooms/"
  description = "Results prefix."
}

variable "results_role_arn" {
  type        = string
  description = "Role the membership uses to write results."
}

variable "table_read_role_arn" {
  type        = string
  description = "Role each association uses to read tables."
}

variable "database_name" {
  type        = string
  description = "Glue database."
}

variable "table_names" {
  type        = map(string)
  description = "Glue tables by dataset key."
}

variable "datasets" {
  description = "Datasets with the analysis rule settings."
  type = map(object({
    description              = string
    allowed_columns          = list(string)
    join_columns             = list(string)
    dimension_columns        = list(string)
    aggregate_columns        = list(object({ function = string, column_names = list(string) }))
    scalar_functions         = list(string)
    output_constraint_column = string
  }))
}

variable "minimum_aggregation_count" {
  type        = number
  description = "Minimum distinct identities behind every output row."
}

variable "allowed_result_receivers" {
  type        = list(string)
  default     = []
  description = "Account IDs allowed to receive results. Empty = every member with CAN_RECEIVE_RESULTS."
}

variable "tags" {
  type        = map(string)
  description = "Tags for the awscc resources (the aws provider default tags do not reach them)."
}
