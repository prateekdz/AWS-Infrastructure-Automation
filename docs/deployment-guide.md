# Deployment Guide

## Empty-account setup

1. Create or select an AWS account and an IAM principal for the bootstrap.
2. Install Terraform and AWS CLI.
3. Create a GitHub repository and add the project.
4. Run the bootstrap Terraform configuration with a unique state bucket name and the GitHub owner/repository numeric IDs. The repository IDs can be read using `gh api user --jq .id` and `gh api repos/OWNER/REPOSITORY --jq .id`.
5. Create the GitHub `production` Environment and required reviewers.
6. Add `AWS_ROLE_ARN` and `TF_STATE_BUCKET` GitHub Secrets.
7. Add `AWS_REGION` and `TF_STATE_KEY` GitHub Variables.
8. Push to `main` or run the workflow manually.
9. Review the plan artifact and approve the production environment.
10. Inspect the workflow validation logs and Terraform outputs.
11. Open `http://<Elastic IP>` in a browser.
12. Collect evidence in `screenshots/`.

## Remote state migration

Before migration, create the state bucket and back up any existing local state:

```powershell
copy terraform\terraform.tfstate terraform\terraform.tfstate.backup
$env:TF_STATE_BUCKET = (terraform -chdir=bootstrap output -raw state_bucket_name)
terraform -chdir=terraform init -migrate-state `
  -backend-config="bucket=$env:TF_STATE_BUCKET" `
  -backend-config="key=project/aws-infrastructure.tfstate" `
  -backend-config="region=us-east-1" `
  -backend-config="encrypt=true" `
  -backend-config="use_lockfile=true"
```

Do not commit the backup or state file.
