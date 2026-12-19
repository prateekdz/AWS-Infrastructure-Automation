variable "name_prefix" {
  description = "Name prefix for networking resources."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Exactly two CIDR blocks for public subnets."
  type        = list(string)
}

variable "enable_ssh" {
  description = "Whether to enable SSH ingress."
  type        = bool
  default     = false
}

variable "allowed_ssh_cidr" {
  description = "Trusted CIDR allowed to reach SSH."
  type        = string
  default     = "0.0.0.0/32"

  validation {
    condition     = !var.enable_ssh || (can(cidrnetmask(var.allowed_ssh_cidr)) && var.allowed_ssh_cidr != "0.0.0.0/0")
    error_message = "When SSH is enabled, allowed_ssh_cidr must be a valid IPv4 CIDR and must not allow the entire internet."
  }
}

variable "common_tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}
