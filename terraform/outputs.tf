output "vpc_id" {
  description = "ID of the custom VPC."
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the two public subnets."
  value       = module.networking.public_subnet_ids
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway."
  value       = module.networking.internet_gateway_id
}

output "route_table_id" {
  description = "ID of the public route table."
  value       = module.networking.route_table_id
}

output "security_group_id" {
  description = "ID of the EC2 security group."
  value       = module.networking.security_group_id
}

output "ec2_instance_id" {
  description = "ID of the EC2 web server."
  value       = module.compute.instance_id
}

output "ec2_public_ip" {
  description = "Public IP address of the EC2 web server."
  value       = module.compute.public_ip
}

output "elastic_ip" {
  description = "Elastic IP allocated to the EC2 web server."
  value       = module.compute.elastic_ip
}

output "application_url" {
  description = "HTTP URL for the Nginx landing page."
  value       = "http://${module.compute.elastic_ip}"
}

output "s3_bucket_name" {
  description = "Name of the private application S3 bucket."
  value       = aws_s3_bucket.application.id
}

output "iam_role_name" {
  description = "Name of the EC2 IAM role."
  value       = module.compute.iam_role_name
}

output "iam_instance_profile_name" {
  description = "Name of the EC2 instance profile."
  value       = module.compute.iam_instance_profile_name
}
