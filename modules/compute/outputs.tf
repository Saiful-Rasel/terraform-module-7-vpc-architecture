output "instance_ids" {
  description = "IDs of all application EC2 instances"
  value       = aws_instance.app[*].id
}

output "private_ips" {
  description = "Private IPv4 addresses of application instances"
  value       = aws_instance.app[*].private_ip
}

output "availability_zones" {
  description = "Availability Zones of application instances"
  value       = aws_instance.app[*].availability_zone
}

output "instance_names" {
  description = "Names of application instances"
  value       = [for instance in aws_instance.app : instance.tags["Name"]]
}
