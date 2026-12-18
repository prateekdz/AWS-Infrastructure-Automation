# Evidence Checklist

Capture only real outputs from AWS, Terraform, or GitHub. Do not fabricate screenshots or URLs.

Deployment run [#3](https://github.com/prateekdz/AWS-Infrastructure-Automation-Using-Terraform-GitHub-Actions-/actions/runs/50323852629) completed successfully, creating 21 resources. The application returned HTTP 200 at [http://44.208.216.235](http://44.208.216.235). S3 and IAM Console evidence is captured below. VPC and EC2 Console evidence is blocked because the signed-in IAM user lacks the required read-only EC2/VPC permissions.

| Evidence | Expected filename | Status |
|---|---|---|
| VPC in AWS Console | `screenshots/vpc.png` | Blocked: missing EC2/VPC read permissions |
| Two public subnets | `screenshots/subnets.png` | Blocked: missing EC2/VPC read permissions |
| Internet Gateway | `screenshots/internet-gateway.png` | Blocked: missing EC2/VPC read permissions |
| Route table and associations | `screenshots/route-table.png` | Blocked: missing EC2/VPC read permissions |
| Security group inbound rules | `screenshots/security-group.png` | Blocked: missing EC2/VPC read permissions |
| EC2 running | `screenshots/ec2-running.png` | Blocked: missing EC2 read permissions |
| Elastic IP association | `screenshots/elastic-ip.png` | Blocked: missing EC2 read permissions |
| Nginx landing page | `screenshots/nginx-page.png` | Captured; verified HTTP 200 |
| S3 bucket | `screenshots/s3-bucket.png` | Captured; application and state buckets listed |
| S3 versioning | `screenshots/s3-versioning.png` | Captured; versioning enabled |
| S3 encryption | `screenshots/s3-encryption.png` | Captured; server-side encryption enabled |
| S3 public access block | `screenshots/s3-public-access-block.png` | Captured; all block settings enabled |
| IAM EC2 role | `screenshots/iam-role.png` | Captured; role summary and permissions |
| IAM instance profile | `screenshots/iam-instance-profile.png` | Captured; profile ARN shown on role summary |
| Remote state bucket | `screenshots/state-bucket.png` | Captured; state bucket and `project/` prefix |
| State locking configuration | `screenshots/state-lock-config.png` | Captured; S3 native lock file enabled |
| GitHub Actions successful workflow | `screenshots/github-actions-workflow.png` | Captured; run #3 succeeded |
| Terraform format logs | `screenshots/terraform-format.png` | Captured; format and shell checks passed |
| Terraform validate logs | `screenshots/terraform-validate.png` | Captured; configuration valid |
| Terraform plan artifact | `screenshots/terraform-plan-artifact.png` | Captured; artifact retained through 2026-12-25 |
| Manual approval evidence | `screenshots/production-approval.png` | Captured; production approval recorded |
| Terraform apply logs | `screenshots/terraform-apply.png` | Captured; 21 added, 0 changed, 0 destroyed |
| Terraform outputs | `screenshots/terraform-outputs.png` | Captured |
| Infrastructure validation logs | `screenshots/infrastructure-validation.png` | Captured; validation job passed |

The AWS Console session is IAM user `guviprateekdwivedi` in account `0880-4091-3586`, region `us-east-1`. The VPC and EC2 pages returned access-denied errors for `ec2:DescribeAccountAttributes`, `ec2:DescribeDhcpOptions`, `ec2:DescribeVpcs`, and `ec2:DescribeInstances`. An account administrator must grant the required least-privilege read-only EC2/VPC permissions before those Console screenshots can be captured.
