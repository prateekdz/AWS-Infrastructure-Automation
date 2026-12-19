# Project 03: AWS Infrastructure Automation Using Terraform & GitHub Actions

This repository implements a reusable AWS infrastructure deployment using Terraform and GitHub Actions. It provisions a public Nginx web server and private supporting resources while using OIDC, encrypted remote state, and a required production approval.

## Project overview

The deployment creates:

- A custom VPC with two public subnets in separate Availability Zones.
- An Internet Gateway, public route table, and EC2 security group.
- An Amazon EC2 web server running Amazon Linux 2023 and Nginx.
- A managed Elastic IP associated with the EC2 instance.
- A least-privilege EC2 role and instance profile.
- A private, versioned, encrypted S3 bucket with public access blocked.
- Terraform state in a separately bootstrapped S3 bucket with native S3 lock files.
- A GitHub Actions plan/apply workflow using OIDC and production environment approval.

## Architecture

```mermaid
flowchart LR
    U[User] -->|HTTP :80| EIP[Elastic IP]
    EIP --> EC2[EC2 / Nginx]
    EC2 -->|Subnet| VPC[VPC]
    VPC --> IGW[Internet Gateway]
    IGW --> Internet
    GHA[GitHub Actions] -->|OIDC AssumeRole| IAM[IAM Deployment Role]
    IAM --> AWS[AWS APIs]
    GHA -->|Plan artifact| P[Approved tfplan]
    P -->|Apply| AWS
    AWS --> S3[Private S3 State / Application Buckets]
```

## Repository structure

```text
.github/workflows/terraform.yml
bootstrap/
terraform/
  backend.tf
  providers.tf
  versions.tf
  main.tf
  variables.tf
  outputs.tf
  locals.tf
  terraform.tfvars.example
  modules/networking/
  modules/compute/
  scripts/validate-infrastructure.sh
docs/
screenshots/
  application/
  aws/
  deployment/
  infrastructure/
  validation/
```

## Prerequisites

- AWS account with permission to create VPC, EC2, IAM, S3, and OIDC resources.
- GitHub repository administration permissions.
- Terraform 1.10 or later (the GitHub Actions workflow uses 1.17.3).
- AWS CLI version 2.
- GitHub Actions enabled.

No AWS access keys are required for GitHub Actions when OIDC is configured.

## 1. Prepare the AWS account

Choose an AWS region and a globally unique S3 state bucket name. Record the GitHub organization or account owner and repository name.

The EC2 role has no AWS API permissions because the web server does not call AWS APIs. SSH is disabled by default.

## 2. Bootstrap remote state and GitHub OIDC

The bootstrap stack must run before the main Terraform backend, because the state bucket cannot store state in itself.

```powershell
cd bootstrap
copy terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
terraform output
```

Set `github_owner`, `github_owner_id`, `github_repository`, `github_repository_id`, `deployment_branch`, and `state_bucket_name` in `terraform.tfvars`. GitHub's immutable OIDC subject includes the owner and repository numeric IDs; the example values correspond to this repository. Do not commit `terraform.tfvars`.

The bootstrap creates:

- The encrypted, versioned, private state S3 bucket.
- The GitHub OIDC provider.
- A GitHub Actions OIDC role for Terraform provisioning.
- A bootstrap IAM policy for Terraform operations.

Copy `github_actions_role_arn` and `state_bucket_name` to GitHub Secrets/Variables.

## 3. Configure GitHub

Create a GitHub Environment named `production` and add required reviewers.

Repository secret:

- `AWS_ROLE_ARN`: the bootstrap `github_actions_role_arn` output.
- `TF_STATE_BUCKET`: the bootstrap `state_bucket_name` output.

Repository variable:

- `AWS_REGION`: AWS region, for example `us-east-1`.
- `TF_STATE_KEY`: for example `project/aws-infrastructure.tfstate`.

Enable GitHub Actions OIDC for the repository. The workflow grants:

- `contents: read` at workflow scope.
- `id-token: write` only to the plan and apply jobs.

## 4. Initialize and migrate Terraform state

Copy the example variables:

```powershell
cd terraform
copy terraform.tfvars.example terraform.tfvars
terraform init `
  -backend-config="bucket=YOUR_STATE_BUCKET" `
  -backend-config="key=project/aws-infrastructure.tfstate" `
  -backend-config="region=us-east-1" `
  -backend-config="encrypt=true" `
  -backend-config="use_lockfile=true"
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

If a local state file exists, it can be migrated with `terraform init -migrate-state` using the same backend options. Back up state before migration.

## 5. GitHub Actions pipeline

The workflow in `.github/workflows/terraform.yml`:

1. Checks out the repository.
2. Checks Terraform formatting and shell syntax.
3. Assumes the OIDC role.
4. Initializes the S3 backend.
5. Validates and plans Terraform.
6. Uploads `tfplan` as a workflow artifact.
7. Waits for the `production` environment approval.
8. Downloads the exact plan artifact.
9. Reinitializes consistently.
10. Applies only `tfplan`.
11. Displays outputs and runs infrastructure validation.

Pull requests run formatting, shell syntax checks, and offline Terraform validation without AWS credentials. Only pushes to `main` and manual runs from `main` can assume the deployment role, create a plan, or reach the approval-gated apply job.

## Variables

| Variable | Description | Default |
|---|---|---|
| `aws_region` | AWS region | `us-east-1` |
| `environment` | Environment name | `dev` |
| `project_name` | Project name and tag prefix | `aws-infra` |
| `vpc_cidr` | VPC CIDR | `10.20.0.0/16` |
| `public_subnet_cidrs` | Two public subnet CIDRs | `10.20.1.0/24`, `10.20.2.0/24` |
| `instance_type` | EC2 instance type | `t3.micro` |
| `ami_id` | Optional AMI; empty means latest Amazon Linux 2023 | empty |
| `allowed_ssh_cidr` | Trusted SSH CIDR | `0.0.0.0/32` |
| `enable_ssh` | Enable SSH ingress | `false` |
| `bucket_name_prefix` | Private S3 bucket prefix | `aws-infra-app` |

## Outputs

The root module exposes VPC ID, subnet IDs, Internet Gateway ID, route table ID, security group ID, EC2 instance ID, Elastic IP, application URL, S3 bucket name, IAM role name, and IAM instance profile name.

## Local validation

```powershell
terraform fmt -recursive
terraform fmt -check -recursive
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform validate
terraform -chdir=bootstrap init -backend=false
terraform -chdir=bootstrap validate
bash -n terraform/modules/compute/userdata.sh terraform/scripts/validate-infrastructure.sh
```

A live plan is possible only after AWS authentication and backend bootstrap:

```powershell
aws sts get-caller-identity
terraform -chdir=terraform plan
```

## Live infrastructure validation

After apply, the workflow runs `terraform/scripts/validate-infrastructure.sh`. It verifies the VPC, two public subnets, Internet Gateway attachment, EC2 running state, Elastic IP association, security group, IAM role, S3 bucket, versioning, encryption, public access blocking, and HTTP landing-page response.

## Live evidence

The latest infrastructure deployment is recorded in [workflow run #9](https://github.com/prateekdz/AWS-Infrastructure-Automation-Using-Terraform-GitHub-Actions-/actions/runs/50465739008). A successful no-change workflow verification is recorded in [run #12](https://github.com/prateekdz/AWS-Infrastructure-Automation-Using-Terraform-GitHub-Actions-/actions/runs/50469670230). The current application URL returned HTTP 200.

### Application

<p align="center">
  <img src="screenshots/application/nginx-page.png" alt="Live AWS Infrastructure Automation landing page" width="960">
</p>

### GitHub Actions deployment

<p align="center">
  <img src="screenshots/deployment/github-actions-success.png" alt="Successful Terraform plan, approval, apply, and validation workflow" width="960">
</p>

## EC2 and Nginx

The separate `userdata.sh` updates Amazon Linux, installs Nginx, enables it at boot, creates a responsive landing page, and starts Nginx. It does not print or store credentials.

Current deployment (workflow run [#9](https://github.com/prateekdz/AWS-Infrastructure-Automation-Using-Terraform-GitHub-Actions-/actions/runs/50465739008)):

```text
http://34.225.85.91
```

The live URL returned HTTP 200 and passed the workflow's post-apply infrastructure validation on 2026-12-19. The Elastic IP may change if the infrastructure is destroyed and recreated.

## Security

- No AWS credentials are committed or printed.
- S3 public access is blocked and bucket ownership is enforced.
- S3 state and application buckets use SSE-S3.
- EC2 root EBS storage is encrypted.
- IMDSv2 is required.
- SSH is disabled by default.
- The EC2 role has no AWS API permissions.
- GitHub Actions authenticates by OIDC.
- The live GitHub Actions role trust was verified to restrict the OIDC audience and subject to this repository's `main` branch or `production` environment.
- The Terraform plan artifact is retained only for seven days.
- The plan is applied only after environment approval.
- `*.tfstate`, plan files, private keys, and environment files are ignored.
- The bootstrap deployment policy still has broad permissions and is not least-privilege; review and scope it before production use.
- The current production environment permits reviewer self-approval and administrator bypass; configure independent reviewers if required.

## Cost considerations

This project is intended to use low-cost resources: EC2, an Elastic IP, and S3 storage. EC2 and Elastic IP charges depend on account and region. NAT Gateways and load balancers are intentionally avoided. AWS Free Tier eligibility and current pricing must be checked in the AWS account.

## Cleanup

Destroy application infrastructure before deleting the remote state bucket:

```powershell
terraform -chdir=terraform destroy
```

Then, after confirming that no state or evidence is required, destroy the bootstrap stack:

```powershell
terraform -chdir=bootstrap destroy
```

Do not run the bootstrap destroy while Terraform state is still required.

## Troubleshooting

- `InvalidClientTokenId`: refresh AWS credentials or configure OIDC before rerunning.
- `backend initialization required`: rerun `terraform init` with the bucket, key, region, encryption, and lock options.
- `NoAvailableIP`: confirm the subnet CIDRs do not overlap or violate VPC limits.
- `AccessDenied`: verify the OIDC role policy and repository trust conditions.
- HTTP timeout: wait for EC2 user data, inspect `/var/log/cloud-init-output.log`, and verify security group port 80.
- Plan/apply mismatch: apply only the artifact downloaded from the same workflow run.

## Submission evidence

Use [docs/evidence-checklist.md](docs/evidence-checklist.md) to record screenshots and logs. Reviewed evidence is grouped under `screenshots/application/`, `screenshots/aws/`, `screenshots/deployment/`, `screenshots/infrastructure/`, and `screenshots/validation/`. Original screenshots are not retained in the repository. No fake screenshots or deployment claims are included.
