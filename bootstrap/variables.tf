variable "aws_region" {
  description = "AWS region for Terraform state infrastructure"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project identifier"
  type        = string
  default     = "terraform-module-7-vpc"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "shared"
}

variable "owner" {
  description = "Resource owner"
  type        = string
  default     = "saiful"
}
