variable "name_prefix" {
  type        = string
  description = "Resource name prefix."
}

variable "database_name" {
  type        = string
  description = "Glue database queried by the saved queries."
}

variable "results_bucket" {
  type        = string
  description = "Results bucket name. Athena writes under athena/."
}

variable "bytes_scanned_cutoff" {
  type        = number
  description = "Per-query scan limit in bytes."
}

variable "named_queries" {
  description = "Saved validation queries, keyed by name, with their SQL text."
  type = map(object({
    description = string
    sql         = string
  }))
  default = {}
}

variable "force_destroy" {
  type        = bool
  default     = false
  description = "Allow the workgroup to be deleted with saved queries inside."
}
