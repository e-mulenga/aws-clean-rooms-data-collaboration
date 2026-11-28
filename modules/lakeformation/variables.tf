variable "database_name" {
  type        = string
  description = "Glue database."
}

variable "table_names" {
  type        = map(string)
  description = "Glue tables by dataset key."
}

variable "bucket_arn" {
  type        = string
  description = "Dataset bucket ARN, registered as a Lake Formation data location."
}

variable "clean_rooms_role_arn" {
  type        = string
  description = "Role Clean Rooms assumes to read the tables. Receives SELECT and DESCRIBE."
}

variable "classification_tag_key" {
  type        = string
  description = "LF tag key labelling tables."
}

variable "classification_tag_value" {
  type        = string
  default     = "pseudonymised"
  description = "LF tag value applied to every table."
}

variable "catalog_id" {
  type        = string
  description = "AWS account ID for the Glue/Lake Formation Data Catalog."
  default     = null
}
