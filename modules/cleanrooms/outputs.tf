output "collaboration_id" {
  value       = local.collaboration_id
  description = "Collaboration ID."
}

output "membership_id" {
  value       = aws_cleanrooms_membership.this.id
  description = "This account's membership ID."
}

output "membership_arn" {
  value       = aws_cleanrooms_membership.this.arn
  description = "This account's membership ARN."
}

output "configured_table_ids" {
  value       = { for k, t in awscc_cleanrooms_configured_table.this : k => t.configured_table_identifier }
  description = "Configured table IDs by dataset key."
}

output "association_names" {
  value       = sort(keys(awscc_cleanrooms_configured_table_association.this))
  description = "Table names to use in collaboration SQL."
}

output "query_log_group" {
  value       = var.query_log_status == "ENABLED" ? aws_cloudwatch_log_group.query_logs[0].name : null
  description = "CloudWatch log group of protected queries."
}
