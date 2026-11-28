variable "database_name" {
  type        = string
  description = "Glue database holding the tables this account contributes."
}

variable "bucket_name" {
  type        = string
  description = "Dataset bucket."
}

variable "datasets" {
  description = "Datasets keyed by table name."
  type = map(object({
    description       = string
    s3_prefix         = string
    skip_header_lines = number
    columns           = list(object({ name = string, type = string }))
  }))
}
