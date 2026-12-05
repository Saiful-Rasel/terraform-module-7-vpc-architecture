variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "subnet_ids" {
  description = "Private application subnet IDs across two Availability Zones"
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) == 2 && length(distinct(var.subnet_ids)) == 2
    error_message = "Exactly two distinct application subnet IDs must be provided."
  }
}

variable "security_group_id" {
  description = "Application EC2 Security Group ID"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Existing EC2 Key Pair name for Bastion-mediated SSH"
  type        = string
}

variable "app_port" {
  description = "Port on which the application web server listens"
  type        = number
  default     = 80
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
