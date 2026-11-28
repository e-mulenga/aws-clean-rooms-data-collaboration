variable "name_prefix" {
  type        = string
  description = "Role name prefix."
}

variable "account_id" {
  type        = string
  description = "Account that owns the membership. Clean Rooms must act for this account only."
}

variable "region" {
  type        = string
  description = "Region of the membership."
}

variable "data_bucket_arn" {
  type        = string
  description = "Dataset bucket the tables read from."
}

variable "results_bucket_arn" {
  type        = string
  description = "Results bucket Clean Rooms writes to."
}

variable "results_prefix" {
  type        = string
  default     = "cleanrooms/"
  description = "Prefix of Clean Rooms results in the results bucket."
}

variable "database_name" {
  type        = string
  description = "Glue database the read role may describe."
}

variable "table_names" {
  type        = list(string)
  description = "Glue tables the read role may read."
}

variable "lake_formation" {
  type        = bool
  description = "Add lakeformation:GetDataAccess to the read role."
}
