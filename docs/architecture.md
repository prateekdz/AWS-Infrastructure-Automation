# Architecture

The root Terraform configuration delegates networking to `terraform/modules/networking` and EC2/IAM to `terraform/modules/compute`. The root module creates the private application S3 bucket.

- The VPC contains exactly two public subnets in available Availability Zones.
- Both subnets receive public IPs and route through the Internet Gateway.
- The EC2 instance is placed in the first subnet.
- A public Elastic IP is associated with the EC2 instance.
- The security group allows inbound HTTP from the internet, optional restricted SSH, and outbound HTTP/HTTPS only.
- The EC2 role has no permissions policy because the web server does not call AWS APIs.
- The remote state bucket and GitHub OIDC role are created by the separate bootstrap configuration.

## Technology choices and design decisions

- Terraform keeps the infrastructure declarative, reviewable, and repeatable. Separate networking and compute modules keep the root configuration focused on composition.
- GitHub Actions automates the same format, validation, plan, and apply sequence for repository changes. The workflow uploads the exact plan it later applies and pauses at the `production` environment for approval.
- GitHub OIDC avoids long-lived AWS access keys in repository secrets. The bootstrap trust policy restricts the audience and repository/branch or environment subject.
- S3 provides remote state, versioning, server-side encryption, public-access blocking, and Terraform's native lock-file mechanism.
- The EC2 instance uses IMDSv2, encrypted root storage, and an instance role without AWS API permissions because the static web server does not need them. SSH is disabled by default.

## Operational considerations

The initial deployment succeeded and a later no-change workflow run verified the deployment path. During review, the deployment role's broad EC2, S3, and IAM permissions were identified as a production risk. An Autopilot baseline generated from the original creation plan still contains broad resource scopes and does not prove complete lifecycle coverage, so it was not adopted or applied. The production environment also allows self-review and administrator bypass.

The app is a single HTTP instance and is not designed for high availability. Fourteen retained screenshots need authentic replacement; current AWS Console access lacks several EC2 describe permissions, and the embedded browser does not provide the requested effective viewport. These evidence limitations are recorded in [the evidence checklist](./evidence-checklist.md).
