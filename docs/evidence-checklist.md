# Evidence Checklist

Capture only real outputs from AWS, Terraform, or GitHub. Do not fabricate screenshots or URLs.

Deployment run [#3](https://github.com/prateekdz/AWS-Infrastructure-Automation-Using-Terraform-GitHub-Actions-/actions/runs/50323852629) completed successfully, creating 21 resources. The application previously returned HTTP 200 at [http://44.208.216.235](http://44.208.216.235), but a fresh check on 2026-12-19 timed out from this environment. The latest workflow plan completed, but its production apply is still waiting for approval. S3 Console evidence is captured below. VPC and EC2 Console evidence is blocked because the available AWS identity lacks the required read-only EC2/VPC permissions.

| Evidence | Expected filename | Status |
|---|---|---|
| VPC in AWS Console | `screenshots/aws/vpc.png` | Blocked: missing EC2/VPC read permissions |
| Two public subnets | `screenshots/aws/subnets.png` | Blocked: missing EC2/VPC read permissions |
| Internet Gateway | `screenshots/aws/internet-gateway.png` | Blocked: missing EC2/VPC read permissions |
| Route table and associations | `screenshots/aws/route-table.png` | Blocked: missing EC2/VPC read permissions |
| Security group inbound rules | `screenshots/aws/security-group.png` | Blocked: missing EC2/VPC read permissions |
| EC2 running | `screenshots/aws/ec2-running.png` | Blocked: missing EC2 read permissions |
| Elastic IP association | `screenshots/aws/elastic-ip.png` | Blocked: missing EC2 read permissions |
| Nginx landing page | `screenshots/application/nginx-page.png` | Captured; verified HTTP 200 |
| S3 bucket | `screenshots/aws/s3-bucket.png` | Recaptured; application and state buckets listed; account header redacted |
| S3 versioning | `screenshots/aws/s3-versioning.png` | Recaptured; versioning enabled; account header redacted |
| S3 encryption | `screenshots/aws/s3-encryption.png` | Recaptured; server-side encryption enabled; account header redacted |
| S3 public access block | `screenshots/aws/s3-public-access-block.png` | Recaptured; cropped capture needs full-page context and all settings visible |
| IAM EC2 role | `screenshots/aws/iam-role.png` | Pre-change role summary captured and account header redacted; after the pending change, recapture to verify no permissions policy remains |
| IAM instance profile | `screenshots/aws/iam-role.png` | Role summary page captured; the instance profile ARN is redacted, so a separate readable profile proof is still needed |
| Remote state bucket | `screenshots/aws/state-bucket.png` | Captured; state bucket and `project/` prefix; account header redacted |
| State locking configuration | `screenshots/infrastructure/state-lock-config.png` | Captured; S3 native lock file enabled |
| GitHub Actions successful workflow | `screenshots/deployment/github-actions-success.png` | Captured |
| GitHub Actions workflow details | `screenshots/deployment/github-actions-workflow.png` | Captured; run #3 succeeded |
| Terraform format logs | `screenshots/validation/terraform-format.png` | Captured; format and shell checks passed |
| Terraform validate logs | `screenshots/validation/terraform-validate.png` | Captured; configuration valid |
| Terraform plan | `screenshots/deployment/terraform-plan.png` | Captured |
| Terraform plan logs | `screenshots/deployment/terraform-plan-log.png` | Captured |
| Terraform plan artifact | `screenshots/deployment/terraform-plan-artifact.png` | Captured; artifact retained through 2026-12-25 |
| Manual approval evidence | `screenshots/deployment/production-approval.png` | Captured; production approval recorded |
| Terraform apply logs | `screenshots/deployment/terraform-apply.png` | Captured; 21 added, 0 changed, 0 destroyed |
| Terraform outputs | `screenshots/deployment/terraform-outputs.png` | Captured |
| Apply validation | `screenshots/validation/terraform-apply-validation.png` | Captured |
| Infrastructure validation logs | `screenshots/validation/infrastructure-validation.png` | Captured; validation job passed |

## Screenshot quality audit

- 21 screenshots were originally inventoried. Four S3 views were recaptured, 16 existing captures were retained, and the 315×76 instance-profile crop was removed as unreadable/redundant. The current organized collection contains 20 images; no original screenshot files are retained.
- 0 of 20 meet the requested 1920×1080 desktop screenshot dimensions. Image widths range from 680 to 1473 pixels and heights from 256 to 3754 pixels; several CI/log screenshots are tall page captures.
- Four S3 views were recaptured from the live AWS Console. They remain below the required dimensions because the available browser viewport does not support 1920×1080; the public-access-block image is tightly cropped and needs a full-context recapture. The 16 retained captures need replacement/revalidation in a 1920×1080-capable environment.
- AWS account headers have been redacted in the S3 bucket, versioning, encryption, state-bucket, and IAM-role images. Account/role ARNs are also redacted where visible.
- Screenshot files are organized by purpose under `application/`, `aws/`, `deployment/`, `infrastructure/`, and `validation/`.
- The current browser environment cannot reach the application and does not provide the 1920×1080 viewport required for a compliant recapture. Do not represent the current screenshots as meeting the requested standard.
- The bootstrap deployment policy still contains broad `ec2:*`, `s3:*`, and `iam:PassRole` permissions on `*`; least-privilege review and redeployment are outstanding.
- Source changes that restrict OIDC to the main branch and production environment are local and have not yet been applied to the deployed bootstrap role.
- The `production` environment currently permits self-review and administrator bypass. An independent reviewer must be configured before this can be treated as an independent approval gate.
- The current workflow changes and security-group/runtime-role changes are local; GitHub has not run the updated workflow or applied those infrastructure changes.

The VPC and EC2 pages returned access-denied errors for `ec2:DescribeAccountAttributes`, `ec2:DescribeDhcpOptions`, `ec2:DescribeVpcs`, and `ec2:DescribeInstances`. An account administrator must grant the required least-privilege read-only EC2/VPC permissions before those Console screenshots can be captured.
