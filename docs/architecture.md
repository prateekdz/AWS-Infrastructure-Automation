# Architecture

The root Terraform configuration delegates networking to `terraform/modules/networking` and EC2/IAM to `terraform/modules/compute`. The root module creates the private application S3 bucket.

- The VPC contains exactly two public subnets in available Availability Zones.
- Both subnets receive public IPs and route through the Internet Gateway.
- The EC2 instance is placed in the first subnet.
- A public Elastic IP is associated with the EC2 instance.
- The security group allows HTTP from the internet and SSH only if explicitly enabled.
- The EC2 role has a small inline EC2 describe-tags policy; it has no S3 access.
- The remote state bucket and GitHub OIDC role are created by the separate bootstrap configuration.
