output "endpoint" {
  description = "RDS PostgreSQL endpoint hostname"
  value       = aws_db_instance.postgres.address
}

output "port" {
  description = "RDS PostgreSQL port"
  value       = aws_db_instance.postgres.port
}

output "database_name" {
  description = "Initial PostgreSQL database name"
  value       = aws_db_instance.postgres.db_name
}

output "username" {
  description = "RDS master username"
  value       = aws_db_instance.postgres.username
}

output "db_instance_id" {
  description = "RDS DB instance identifier"
  value       = aws_db_instance.postgres.id
}

output "subnet_group_name" {
  description = "RDS DB subnet group name"
  value       = aws_db_subnet_group.database.name
}
