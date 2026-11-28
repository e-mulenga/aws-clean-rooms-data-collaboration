output "database_name" {
  value       = aws_glue_catalog_database.this.name
  description = "Glue database name."
}

output "table_names" {
  value       = { for k, t in aws_glue_catalog_table.this : k => t.name }
  description = "Glue table names by dataset key."
}
