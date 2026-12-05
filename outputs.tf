output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = module.vpc.public_subnet_ids
}

output "app_subnet_ids" {
  description = "IDs of private application subnets"
  value       = module.vpc.app_subnet_ids
}

output "database_subnet_ids" {
  description = "IDs of private database subnets"
  value       = module.vpc.database_subnet_ids
}

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer"
  value       = module.alb.dns_name
}

output "bastion_public_ip" {
  description = "Public IP of the Bastion host"
  value       = module.bastion.public_ip
}

output "app_private_ips" {
  description = "Private IP addresses of application instances"
  value       = module.compute.private_ips
}

output "app_instance_ids" {
  description = "Application EC2 instance IDs"
  value       = module.compute.instance_ids
}

output "database_endpoint" {
  description = "Private RDS PostgreSQL endpoint"
  value       = module.database.endpoint
}

output "database_port" {
  description = "RDS PostgreSQL port"
  value       = module.database.port
}

output "database_name" {
  description = "Initial PostgreSQL database name"
  value       = module.database.database_name
}

output "database_username" {
  description = "RDS master username"
  value       = module.database.username
}
