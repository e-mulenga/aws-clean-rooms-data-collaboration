output "collaboration_id" {
  value       = module.cleanrooms.collaboration_id
  description = "Clean Rooms collaboration ID (share it with invited members)."
}

output "membership_id" {
  value       = module.cleanrooms.membership_id
  description = "This account's membership ID, used by scripts/run-query.sh."
}

output "table_names_in_sql" {
  value       = module.cleanrooms.association_names
  description = "Table names to use in collaboration queries."
}

output "data_bucket_name" {
  value       = module.data_lake.data_bucket_name
  description = "Where pseudonymised dataset files are uploaded."
}

output "results_bucket_name" {
  value       = module.data_lake.results_bucket_name
  description = "Where query results land (cleanrooms/ and athena/)."
}

output "glue_database" {
  value       = module.glue.database_name
  description = "Glue database."
}

output "athena_workgroup" {
  value       = module.athena.workgroup_name
  description = "Athena validation workgroup."
}

output "query_log_group" {
  value       = module.cleanrooms.query_log_group
  description = "Protected query log group."
}

output "alert_topic_arn" {
  value       = var.enable_alarms ? module.monitoring[0].topic_arn : null
  description = "Ireland alert topic."
}

output "key_strategy" {
  value       = local.key_strategy
  description = "Landing Zone key_strategy (informational: Ireland resources use AWS-managed encryption)."
}

output "github_deploy_roles" {
  value       = var.github_repository == "" ? null : { plan = module.iam[0].plan_role_arn, apply = module.iam[0].apply_role_arn }
  description = "OIDC role ARNs for GitHub Actions."
}
