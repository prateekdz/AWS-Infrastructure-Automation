# Evidence Checklist

Capture only real outputs from AWS, Terraform, or GitHub. Do not fabricate screenshots or URLs.

Deployment run [#3](https://github.com/prateekdz/AWS-Infrastructure-Automation-Using-Terraform-GitHub-Actions-/actions/runs/50323852629) completed successfully, creating 21 resources. The application returned HTTP 200 at [http://44.208.216.235](http://44.208.216.235). GitHub and Terraform evidence is captured below; AWS Console-specific screenshots remain pending.

| Evidence | Expected filename | Status |
|---|---|---|
| VPC in AWS Console | `screenshots/vpc.png` | Pending AWS Console capture |
| Two public subnets | `screenshots/subnets.png` | Pending AWS Console capture |
| Internet Gateway | `screenshots/internet-gateway.png` | Pending AWS Console capture |
| Route table and associations | `screenshots/route-table.png` | Pending AWS Console capture |
| Security group inbound rules | `screenshots/security-group.png` | Pending AWS Console capture |
| EC2 running | `screenshots/ec2-running.png` | Pending AWS Console capture |
| Elastic IP association | `screenshots/elastic-ip.png` | Pending AWS Console capture |
| Nginx landing page | `screenshots/nginx-page.png` | Captured; verified HTTP 200 |
| S3 bucket | `screenshots/s3-bucket.png` | Pending AWS Console capture |
| S3 versioning | `screenshots/s3-versioning.png` | Pending AWS Console capture |
| S3 encryption | `screenshots/s3-encryption.png` | Pending AWS Console capture |
| S3 public access block | `screenshots/s3-public-access-block.png` | Pending AWS Console capture |
| IAM EC2 role | `screenshots/iam-role.png` | Pending AWS Console capture |
| IAM instance profile | `screenshots/iam-instance-profile.png` | Pending AWS Console capture |
| Remote state bucket | `screenshots/state-bucket.png` | Pending AWS Console capture |
| State locking configuration | `screenshots/state-lock-config.png` | Captured; S3 native lock file enabled |
| GitHub Actions successful workflow | `screenshots/github-actions-workflow.png` | Captured; run #3 succeeded |
| Terraform format logs | `screenshots/terraform-format.png` | Captured; format and shell checks passed |
| Terraform validate logs | `screenshots/terraform-validate.png` | Captured; configuration valid |
| Terraform plan artifact | `screenshots/terraform-plan-artifact.png` | Captured; artifact retained through 2026-12-25 |
| Manual approval evidence | `screenshots/production-approval.png` | Captured; production approval recorded |
| Terraform apply logs | `screenshots/terraform-apply.png` | Captured; 21 added, 0 changed, 0 destroyed |
| Terraform outputs | `screenshots/terraform-outputs.png` | Captured |
| Infrastructure validation logs | `screenshots/infrastructure-validation.png` | Captured; validation job passed |
