output "instance_id" {
  value = aws_instance.web.id
}

output "public_ip" {
  value = aws_eip.web.public_ip
}

output "elastic_ip" {
  value = aws_eip.web.public_ip
}

output "iam_role_name" {
  value = aws_iam_role.ec2.name
}

output "iam_instance_profile_name" {
  value = aws_iam_instance_profile.ec2.name
}
