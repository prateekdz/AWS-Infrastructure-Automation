# Evidence Checklist

Capture only real outputs from AWS, Terraform, or GitHub. Do not fabricate screenshots or URLs.

## Latest workflow

Workflow run [#14](https://github.com/prateekdz/AWS-Infrastructure-Automation-Using-Terraform-GitHub-Actions-/actions/runs/50471850506) completed successfully on 2026-12-19. Format, validation, planning, production approval, apply, outputs, and infrastructure validation all passed. Its reviewed plan had no infrastructure changes. The exact plan artifact was uploaded before the production gate. Run #14 used the validator version committed at that time; the stricter working-tree checks listed below have not yet been exercised by a later workflow.

The application is available at [http://34.225.85.91](http://34.225.85.91). It returned `HTTP 200` and passed the workflow's post-apply infrastructure validation.

The earlier infrastructure deployment is recorded in [run #9](https://github.com/prateekdz/AWS-Infrastructure-Automation-Using-Terraform-GitHub-Actions-/actions/runs/50465739008). Do not describe its plan as the latest plan; run #14 was a no-change verification.

| Evidence | Repository file | Status and limits |
|---|---|---|
| VPC, two public subnets, Internet Gateway, route table, security group | Terraform configuration and workflow validation | Provisioned and API-validated by the workflow. Fresh AWS Console screenshots are unavailable because the Console identity is denied the required EC2 describe actions. |
| EC2 instance and Elastic IP | Terraform configuration, `screenshots/application/nginx-page.png` | Running instance and EIP association passed infrastructure validation; the application screenshot shows the current live page. |
| Nginx landing page | `screenshots/application/nginx-page.png` | Captured from the live URL at 1920×1080; HTTP 200 verified. |
| Application S3 bucket | `screenshots/aws/s3-bucket.png`, `s3-versioning.png`, `s3-encryption.png`, `s3-public-access-block.png` | API checks confirm the current bucket's versioning, AES256 encryption, bucket-owner-enforced ownership, and all four public-access blocks. The Console screenshots are historical and do not prove current settings. |
| EC2 IAM role | `screenshots/aws/iam-role.png` | Historical Console capture. Live IAM checks confirm `aws-infra-dev-ec2-role` trusts EC2 and has no inline or attached permissions. |
| Remote state bucket | `screenshots/aws/state-bucket.png` | Historical Console capture. Live API checks confirm `prateekdz-aws-infra-tfstate-2026` is versioned, AES256-encrypted, owner-enforced, and has all public-access blocks enabled; the configured state object exists. |
| State locking configuration | `screenshots/infrastructure/state-lock-config.png` | Current GitHub source capture at 1920×1080 shows `use_lockfile = true`. |
| GitHub Actions OIDC trust | `bootstrap/main.tf` | Live IAM trust was verified with audience `sts.amazonaws.com` and subject restrictions for this repository's `main` branch and `production` environment. |
| Deployment role permissions | `bootstrap/main.tf` | Still broad (`ec2:*`, `s3:*`, and `iam:PassRole` on `*`). Autopilot generated a baseline from run #9's original creation plan, but its output still contains broad resource scopes and does not prove complete lifecycle coverage, so it was not adopted. |
| Successful workflow | `screenshots/deployment/github-actions-success.png` | Captured from the real run #14 page at 1920×1080; shows successful jobs, the production approval, and the plan artifact. |
| Production approval | `screenshots/deployment/production-approval.png` | Captured from the real run #14 page at 1920×1080; shows the reviewer approval, `production` environment, and plan artifact. |
| Workflow source | `screenshots/deployment/github-actions-workflow.png` and `github-actions-workflow-part-02.png` through `github-actions-workflow-part-05.png` | Five consecutive 1920×1080 captures cover all 169 lines of the committed GitHub `main` source at `a7695d4`. They do not represent uncommitted local workflow edits. |
| Format and validation logs | `screenshots/validation/terraform-format.png`, `terraform-validate.png` | Run #14 passed format, shell, init, and validate. Detailed log screenshots remain historical because GitHub requires web sign-in to view logs. |
| Plan and plan artifact | `screenshots/deployment/terraform-plan.png`, `terraform-plan-log.png` | The current no-change result is confirmed by run #14. The obsolete cropped artifact image was removed; the successful workflow capture shows the artifact. Existing detailed plan/log images are historical. |
| Apply and outputs | `screenshots/deployment/terraform-apply.png`, `terraform-outputs.png` | Run #14 apply and outputs passed. Existing detailed screenshots are historical. |
| Apply and infrastructure validation | `screenshots/validation/terraform-apply-validation.png`, `infrastructure-validation.png` | Run #14 completed both successfully using the then-current validator. The working-tree validator now also checks the exact Internet Gateway route target, IPv4-only HTTP/SSH ingress and egress sources, EC2 role trust and empty permissions, instance-profile membership, AES256, and bucket ownership controls. These added checks need a subsequent successful workflow run before claiming live evidence for them. Existing detailed screenshots are historical. |

## Screenshot audit

- 21 images were initially found. The unreadable instance-profile crop and obsolete cropped plan-artifact image were removed. Four additional workflow-source frames were added, leaving 23 screenshots.
- The application, successful workflow, production approval, state-lock configuration, and all five workflow-source frames are 1920×1080. Nine of 23 retained images meet the requested resolution; the other 14 need authentic recapture.
- All 23 retained screenshots were visually inspected. The 14 historical or incomplete images are individually listed below with the issue and the required replacement.
- Existing AWS S3 and IAM captures are historical; the current configuration was checked through AWS APIs where access allowed. Some historical captures contain baked-in account/role redactions that cannot be removed authentically from the existing images.
- Fresh VPC, subnet, EC2, EIP, route-table, and security-group Console captures could not be obtained: the Console identity is denied `ec2:DescribeAccountAttributes`, `ec2:DescribeVpcs`, `ec2:DescribeSubnets`, `ec2:DescribeInstances`, `ec2:DescribeAddresses`, `ec2:DescribeRouteTables`, and `ec2:DescribeSecurityGroups`.
- No separate AWS Console screenshots currently document EC2 instance details, Elastic IP, VPC, subnets, Internet Gateway, route table/associations, or security-group rules. The Terraform configuration does not create CloudWatch resources.
- GitHub Actions detailed log pages require web sign-in. Current run results were verified from the workflow run and available CLI evidence; historical log screenshots are identified above.
- An embedded-browser AWS Console capture was tested but discarded: it rendered the Console in a 923×519 area despite reporting a 1920×1080 emulated viewport. It did not meet the screenshot standards.
- No cropped or resized substitute is presented as fresh AWS Console evidence.

### Screenshots needing replacement

| File | Resolution | Problem | Required correction |
|---|---:|---|---|
| `screenshots/aws/iam-role.png` | 1473×728 | Historical role view; does not show the current role's empty permission set. | Recapture the current role's permissions and trust relationship from IAM at 1920×1080; use separate consecutive views if both tabs cannot fit. |
| `screenshots/aws/s3-bucket.png` | 1465×724 | Shows the previous application-bucket suffix and contains baked-in redaction. | Capture the current bucket listing and names from the real S3 Console; do not try to remove baked-in redactions. |
| `screenshots/aws/s3-encryption.png` | 1465×724 | Historical bucket settings, not current proof. | Capture the current application bucket's default encryption section at 1920×1080. |
| `screenshots/aws/s3-public-access-block.png` | 999×563 | Cropped before the final public-access-block setting. | Recapture all four enabled block settings and the section heading without cutting off the last setting. |
| `screenshots/aws/s3-versioning.png` | 1465×724 | Shows the previous application bucket, not current proof. | Capture the current application bucket's versioning section at 1920×1080. |
| `screenshots/aws/state-bucket.png` | 1453×779 | Historical Console capture; does not prove current state-bucket settings. | Capture current state-bucket properties and its state object in separate full-resolution views if necessary. |
| `screenshots/deployment/terraform-apply.png` | 1039×1179 | Historical run capture; not the latest apply evidence. | Capture the latest run's apply result from the real GitHub Actions page after web sign-in. |
| `screenshots/deployment/terraform-outputs.png` | 1039×3754 | Excessively tall capture; shows the retired Elastic IP. | Capture current outputs in consecutive 1920×1080 views with all output lines readable. |
| `screenshots/deployment/terraform-plan-log.png` | 1039×1229 | Historical plan log; not the latest run. | Capture the latest plan log from GitHub Actions after web sign-in; split it into overlapping views if needed. |
| `screenshots/deployment/terraform-plan.png` | 1039×1104 | Historical plan capture; not the latest run. | Capture the current plan result and summary from the real workflow run at 1920×1080. |
| `screenshots/validation/infrastructure-validation.png` | 1039×1404 | Historical validation output; predates current validator refinements. | Run the updated validator in a later workflow and capture its complete log from the real run. |
| `screenshots/validation/terraform-apply-validation.png` | 1039×1154 | Historical validation output; predates current validator refinements. | Capture the updated apply-validation step after the new workflow completes. |
| `screenshots/validation/terraform-format.png` | 1039×904 | Historical log capture; not the latest run. | Capture the current format-check step from GitHub Actions after web sign-in. |
| `screenshots/validation/terraform-validate.png` | 1039×1204 | Historical log capture; not the latest run. | Capture the current validation step from GitHub Actions after web sign-in. |

## Remaining security and approval work

- The bootstrap deployment policy still contains broad `ec2:*`, `s3:*`, and `iam:PassRole` permissions on `*`. Autopilot generated a baseline from the original creation plan, but it still contains broad resource scopes (including an EC2 statement with `Resource: "*"`) and cannot establish complete lifecycle permissions from that one plan. The result was not adopted; least-privilege deployment permissions remain unresolved.
- The live GitHub Actions role trust was verified and matches the repository's OIDC audience and `main`/`production` subject restrictions.
- The `production` environment has one required reviewer (`prateekdz`), permits self-review, and permits administrator bypass. Run #14 passed its approval gate, but this is not an independent review gate. Configure another reviewer and disable self-review/bypass if organizational policy requires independent approval.
