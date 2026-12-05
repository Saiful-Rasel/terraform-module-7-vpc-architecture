variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where security groups will be created"
  type        = string
}

variable "admin_cidr" {
  description = "Your public IPv4 address in CIDR notation, preferably /32"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.admin_cidr)) && tonumber(split("/", var.admin_cidr)[1]) == 32
    error_message = "admin_cidr must be a valid IPv4 /32 CIDR, such as 203.0.113.10/32."
  }
}

variable "app_port" {
  description = "HTTP port used by application instances"
  type        = number
  default     = 80
}

variable "database_port" {
  description = "PostgreSQL database port"
  type        = number
  default     = 5432
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
