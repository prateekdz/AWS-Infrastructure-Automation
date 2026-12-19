mock_provider "aws" {
  mock_data "aws_ami" {
    defaults = {
      id = "ami-0123456789abcdef0"
    }
  }

  mock_data "aws_availability_zones" {
    defaults = {
      names = ["us-east-1a", "us-east-1b"]
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = jsonencode({
        Version = "2012-10-17"
        Statement = [{
          Effect = "Allow"
          Action = "sts:AssumeRole"
          Principal = {
            Service = "ec2.amazonaws.com"
          }
        }]
      })
    }
  }
}

mock_provider "random" {
  mock_resource "random_id" {
    defaults = {
      hex = "deadbeef"
    }
  }
}

run "accept_default_inputs" {
  command = plan
}

run "reject_ipv6_vpc_cidr" {
  command = plan

  variables {
    vpc_cidr = "2001:db8::/32"
  }

  expect_failures = [var.vpc_cidr]
}

run "reject_duplicate_subnets" {
  command = plan

  variables {
    public_subnet_cidrs = ["10.20.1.0/24", "10.20.1.0/24"]
  }

  expect_failures = [var.public_subnet_cidrs]
}

run "reject_bucket_name_over_63_characters" {
  command = plan

  variables {
    environment        = "abcdefghijklmnopqrst"
    bucket_name_prefix = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  }

  expect_failures = [var.bucket_name_prefix]
}
