variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "VPC CIDR must be a valid IPv4 CIDR block."
  }
}

variable "availability_zones" {
  description = "Availability Zones for subnet placement"
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) == 2 && length(distinct(var.availability_zones)) == 2
    error_message = "Exactly two unique Availability Zones are required."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)

  validation {
    condition = (
      length(var.public_subnet_cidrs) == 2 &&
      alltrue([for cidr in var.public_subnet_cidrs : can(cidrnetmask(cidr))])
    )
    error_message = "Exactly two valid public subnet CIDRs are required."
  }
}

variable "app_subnet_cidrs" {
  description = "CIDR blocks for application subnets"
  type        = list(string)

  validation {
    condition = (
      length(var.app_subnet_cidrs) == 2 &&
      alltrue([for cidr in var.app_subnet_cidrs : can(cidrnetmask(cidr))])
    )
    error_message = "Exactly two valid application subnet CIDRs are required."
  }
}

variable "database_subnet_cidrs" {
  description = "CIDR blocks for database subnets"
  type        = list(string)

  validation {
    condition = (
      length(var.database_subnet_cidrs) == 2 &&
      alltrue([for cidr in var.database_subnet_cidrs : can(cidrnetmask(cidr))])
    )
    error_message = "Exactly two valid database subnet CIDRs are required."
  }
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
