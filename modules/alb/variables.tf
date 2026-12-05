variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the ALB target group"
  type        = string
}

variable "subnet_ids" {
  description = "Public subnet IDs for the internet-facing ALB"
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2 && length(distinct(var.subnet_ids)) == length(var.subnet_ids)
    error_message = "At least two distinct public subnet IDs must be provided."
  }
}

variable "security_group_id" {
  description = "ALB Security Group ID"
  type        = string
}

variable "instance_ids" {
  description = "Application EC2 instance IDs to register in the target group"
  type        = list(string)

  validation {
    condition     = length(var.instance_ids) >= 2 && length(distinct(var.instance_ids)) == length(var.instance_ids)
    error_message = "At least two distinct application instance IDs must be provided."
  }
}

variable "app_port" {
  description = "Application HTTP port"
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "HTTP path used by the ALB health check"
  type        = string
  default     = "/"
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
