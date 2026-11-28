output "table_read_role_arn" {
  value       = aws_iam_role.table_read.arn
  description = "Role each table association assumes."
}

output "results_role_arn" {
  value       = aws_iam_role.results.arn
  description = "Role the membership uses to write results."
}
