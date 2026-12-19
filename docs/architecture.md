# Architecture

The root Terraform configuration delegates networking to `terraform/modules/networking` and EC2/IAM to `terraform/modules/compute`. The root module creates the private application S3 bucket.

- The VPC contains exactly two public subnets in available Availability Zones.
- Both subnets receive public IPs and route through the Internet Gateway.
- The EC2 instance is placed in the first subnet.
- A public Elastic IP is associated with the EC2 instance.
- The security group allows inbound HTTP from the internet, optional restricted SSH, and outbound HTTP/HTTPS only.
- The EC2 role has no permissions policy because the web server does not call AWS APIs.
- The remote state bucket and GitHub OIDC role are created by the separate bootstrap configuration.
