# Evidence Checklist

Capture only real outputs from AWS, Terraform, or GitHub. Do not fabricate screenshots or URLs.

## Latest deployment

Workflow run [#9](https://github.com/prateekdz/AWS-Infrastructure-Automation-Using-Terraform-GitHub-Actions-/actions/runs/50465739008) completed successfully on 2026-12-19. Its reviewed plan created 20 resources, changed 0, and destroyed 0. The exact plan artifact was uploaded before the production gate; the gate was approved and the apply plus infrastructure validation passed.

The deployed application is available at [http://34.225.85.91](http://34.225.85.91). It returned `HTTP 200 OK` from this environment, and the workflow's post-apply validation passed. Terraform outputs and resource validation are in the linked workflow run.

Workflow run [#12](https://github.com/prateekdz/AWS-Infrastructure-Automation-Using-Terraform-GitHub-Actions-/actions/runs/50469670230) also completed successfully. Its plan had no infrastructure changes; the production gate, apply, outputs, and infrastructure validation passed.

| Evidence | Expected filename | Current status |
|---|---|---|
| VPC, two public subnets, Internet Gateway, route table, security group | `screenshots/aws/vpc.png`, `screenshots/aws/subnets.png`, `screenshots/aws/internet-gateway.png`, `screenshots/aws/route-table.png`, `screenshots/aws/security-group.png` | Resources were provisioned and API-validated by run #9; no fresh AWS Console screenshots captured |
| EC2 instance and Elastic IP | `screenshots/aws/ec2-running.png`, `screenshots/aws/elastic-ip.png` | Running instance and EIP association validated by run #9; no fresh AWS Console screenshots captured |
| Nginx landing page | `screenshots/application/nginx-page.png` | Captured from the live URL with Playwright/Chromium at 1920×1080; HTTP 200 verified |
| Application S3 bucket settings | `screenshots/aws/s3-bucket.png`, `screenshots/aws/s3-versioning.png`, `screenshots/aws/s3-encryption.png`, `screenshots/aws/s3-public-access-block.png` | Live API checks confirm bucket `aws-infra-app-dev-9d55ab8b` has versioning, AES256 encryption, bucket-owner-enforced ownership, and all four public-access blocks; existing Console screenshots are older and must be refreshed |
| EC2 IAM role and instance profile | `screenshots/aws/iam-role.png`, `iam-instance-profile.png` | Live IAM checks confirm `aws-infra-dev-ec2-role` trusts EC2 and has no inline or attached permissions; existing screenshot is historical and needs a fresh Console capture |
| Remote state bucket | `screenshots/aws/state-bucket.png` | Live API checks confirm `prateekdz-aws-infra-tfstate-2026` is versioned, AES256-encrypted, owner-enforced, and has all public-access blocks enabled; `project/aws-infrastructure.tfstate` exists; existing Console screenshot is historical |
| State locking configuration | `screenshots/infrastructure/state-lock-config.png` | Recaptured from the current GitHub source page at 1920×1080; shows the complete S3 backend block with `use_lockfile = true` |
| GitHub Actions OIDC trust | `bootstrap/main.tf` | Live IAM role trust verified: audience is `sts.amazonaws.com`; subjects are limited to this repository's `main` branch and `production` environment |
| GitHub Actions deployment-role permissions | `bootstrap/main.tf` | Still overly broad (`ec2:*`, `s3:*`, and `iam:PassRole` on `*`); least-privilege generation is blocked by Windows Application Control |
| Successful GitHub Actions run | `screenshots/deployment/github-actions-success.png` | Recaptured from the real run #9 page at 1920×1080; shows all jobs successful, approval, and the uploaded plan artifact |
| Workflow source and validation | `screenshots/deployment/github-actions-workflow.png`, `screenshots/validation/terraform-format.png`, `terraform-validate.png` | Workflow source was recaptured at 1920×1080. Format, shell, init, and validate jobs passed in run #12; detailed log screenshots remain historical because GitHub requires web sign-in to view logs |
| Terraform plan and artifact | `screenshots/deployment/terraform-plan.png`, `terraform-plan-log.png` | The run #9 plan artifact is shown in `github-actions-success.png` and was reviewed before approval. The older detailed plan/log screenshots are not current |
| Production approval | `screenshots/deployment/production-approval.png` | Recaptured from the real run #12 page at 1920×1080; shows the required production approval and successful no-change apply |
| Terraform apply and outputs | `screenshots/deployment/terraform-apply.png`, `terraform-outputs.png` | Apply and outputs passed in run #9; existing screenshots are historical |
| Apply and infrastructure validation | `screenshots/validation/terraform-apply-validation.png`, `infrastructure-validation.png` | Run #9 completed both validations successfully; existing screenshots are historical |

## Screenshot audit

- 21 images were originally discovered. The unreadable instance-profile crop was removed, and the obsolete cropped plan-artifact image was removed after its evidence was consolidated into `github-actions-success.png`. There are now 19 screenshots.
- Four retained screenshots were replaced or refreshed with authentic Playwright/Chromium captures at a 1920×1080 viewport and device scale factor 1: the successful run, production approval, workflow source, and backend locking configuration. The live application screenshot also remains verified at those dimensions.
- 5 of the 19 current screenshots meet the requested 1920×1080 dimensions. The other 14 are retained historical captures with inconsistent dimensions, including cropped AWS Console pages and long CI log pages.
- The historical AWS screenshots are not current proof: the S3 pages show the previous bucket suffix `3d7e7067`, the public-access-block capture cuts off before the final setting, and the IAM role capture predates the current role having no attached permissions. Old apply/output screenshots show the retired Elastic IP `44.208.216.235`, not the current `34.225.85.91`.
- Fresh AWS Console screenshots were not captured. The Console session authenticated, but the IAM user is denied `ec2:DescribeAccountAttributes`, `ec2:DescribeVpcs`, `ec2:DescribeSubnets`, `ec2:DescribeInstances`, `ec2:DescribeAddresses`, `ec2:DescribeRouteTables`, and `ec2:DescribeSecurityGroups`. S3/IAM details that the identity could read were verified through AWS APIs. The shared Console viewport also could not produce a saved image matching the required 1920×1080 viewport, so no resized capture was substituted. GitHub Actions log pages require GitHub web sign-in; current run results were verified through the GitHub CLI instead.
- The AWS Console screenshots must be refreshed from the actual console before being presented as evidence of the latest deployment. Do not resize or fabricate them.
- Account and role identifiers remain redacted in existing AWS screenshots where visible.

## Remaining security and approval work

- The bootstrap deployment policy still contains broad `ec2:*`, `s3:*`, and `iam:PassRole` permissions on `*`. The IAM policy generation workflow was blocked by Windows Application Control, so least-privilege deployment permissions remain unresolved.
- The live GitHub Actions role trust was verified and matches the repository's OIDC audience and `main`/`production` subject restrictions.
- The `production` environment has one required reviewer (`prateekdz`), permits self-review, and permits administrator bypass. Run #9 was approved by that reviewer as requested, but this is not an independent review gate. Configure a second reviewer and disable self-review/bypass if organizational policy requires independent approval.
