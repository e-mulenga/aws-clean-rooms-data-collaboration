variable "name_prefix" {
  type        = string
  description = "Resource name prefix."
}

variable "account_id" {
  type        = string
  description = "Account ID, used only to make bucket names unique."
}

variable "region" {
  type        = string
  description = "Region of the buckets."
}

variable "noncurrent_expiry_days" {
  type        = number
  description = "Days old versions of dataset files are kept."
}

variable "results_expiry_days" {
  type        = number
  description = "Days query results are kept."
}

variable "force_destroy" {
  type        = bool
  default     = false
  description = "Allow Terraform to empty the buckets on destroy."
}
