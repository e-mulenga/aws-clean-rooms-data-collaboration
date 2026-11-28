output "data_bucket_name" {
  value       = aws_s3_bucket.data.id
  description = "Bucket holding the pseudonymised dataset files."
}

output "data_bucket_arn" {
  value       = aws_s3_bucket.data.arn
  description = "ARN of the dataset bucket."
}

output "results_bucket_name" {
  value       = aws_s3_bucket.results.id
  description = "Bucket receiving Clean Rooms and Athena results."
}

output "results_bucket_arn" {
  value       = aws_s3_bucket.results.arn
  description = "ARN of the results bucket."
}
