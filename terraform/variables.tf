variable "aws_region" {
  description = "AWS region in which to deploy the infrastructure."
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Deployment environment name."
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,18}[a-z0-9]$", var.environment))
    error_message = "environment must be 2-20 characters, start and end with a lowercase letter or number, and contain only lowercase letters, numbers, and hyphens."
  }
}

variable "project_name" {
  description = "Project name used for naming and tagging."
  type        = string
  default     = "aws-infra"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,30}$", var.project_name))
    error_message = "project_name must contain only lowercase letters, numbers, and hyphens (3-30 characters)."
  }
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the custom VPC."
  type        = string
  default     = "10.20.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "public_subnet_cidrs" {
  description = "Exactly two public subnet CIDR blocks."
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 2 && length(toset(var.public_subnet_cidrs)) == 2 && alltrue([for cidr in var.public_subnet_cidrs : can(cidrnetmask(cidr))])
    error_message = "public_subnet_cidrs must contain exactly two unique, valid IPv4 CIDR blocks."
  }
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Optional AMI ID. Leave empty to discover the latest Amazon Linux 2023 AMI."
  type        = string
  default     = ""
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to reach SSH when SSH is enabled."
  type        = string
  default     = "0.0.0.0/32"

  validation {
    condition     = !var.enable_ssh || (can(cidrnetmask(var.allowed_ssh_cidr)) && var.allowed_ssh_cidr != "0.0.0.0/0")
    error_message = "When SSH is enabled, allowed_ssh_cidr must be a valid IPv4 CIDR and must not allow the entire internet."
  }
}

variable "enable_ssh" {
  description = "Whether to create an SSH ingress rule."
  type        = bool
  default     = false
}

variable "bucket_name_prefix" {
  description = "Prefix for the private application S3 bucket name."
  type        = string
  default     = "aws-infra-app"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,34}[a-z0-9]$", var.bucket_name_prefix)) && length(var.bucket_name_prefix) + length(var.environment) + 10 <= 63
    error_message = "bucket_name_prefix must start and end with a lowercase letter or number, use only lowercase letters, numbers, and hyphens, and leave the final bucket name at 63 characters or fewer."
  }
}
