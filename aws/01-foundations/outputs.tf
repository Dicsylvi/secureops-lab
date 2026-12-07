
output "app_security_group_id" {
  description = "Application workload security group ID"
  value       = aws_security_group.app.id
}

output "db_security_group_id" {
  description = "Database workload security group ID"
  value       = aws_security_group.db.id
}

output "isolated_security_group_id" {
  description = "Isolated security group ID"
  value       = aws_security_group.isolated.id
}
