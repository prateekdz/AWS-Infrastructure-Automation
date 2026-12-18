variable "name_prefix" {
  description = "Name prefix for compute resources."
  type        = string
}

variable "ami_id" {
  description = "Optional AMI ID. Empty selects the latest Amazon Linux 2023 AMI."
  type        = string
  default     = ""
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "subnet_id" {
  description = "Public subnet for the EC2 instance."
  type        = string
}

variable "security_group_id" {
  description = "Security group for the EC2 instance."
  type        = string
}

variable "common_tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}
