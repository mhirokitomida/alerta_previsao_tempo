# Operations

## Plan, Apply and Validate

Open `notebooks/02_plan_apply_validate.ipynb` in VS Code Jupyter.

Run cells in order:

1. Load `.env` and validate `AWS_PROFILE=dev`.
2. Validate AWS CLI, Terraform and `aws sts get-caller-identity`.
3. Package Lambdas.
4. Run `terraform init`, `terraform fmt`, `terraform validate`.
5. Run `terraform plan -out=tfplan` and `terraform show tfplan`.
6. Review the plan.
7. Set `RUN_TERRAFORM_APPLY = True` in the apply cell and run it manually.
8. Optionally set the Tomorrow.io secret and create SNS subscriptions.
9. Run validation cells.

The notebook requires manual apply approval.

## Insert Tomorrow.io Secret

After Terraform apply, either run the notebook post-apply cell or run:

```powershell
.\scripts\set_tomorrow_secret.ps1
```

The script reads `TOMORROW_API_KEY` from `.secrets` and writes it to the Secrets Manager secret created by Terraform. It does not print the secret value.

## Create SNS Email Subscriptions

Add a comma-separated list to `.secrets`:

```text
SNS_ALERT_EMAILS=you@example.com,another@example.com
```

Then run:

```powershell
.\scripts\create_sns_subscriptions.ps1
```

Each recipient must confirm the AWS SNS subscription email before alerts can be delivered.

## Destroy and Validate

Open `notebooks/03_destroy_validate.ipynb` in VS Code Jupyter.

Run cells in order:

1. Load `.env` and validate `AWS_PROFILE=dev`.
2. Validate AWS identity.
3. Show resources before destroy.
4. Set `RUN_TERRAFORM_DESTROY = True` in the destroy cell and run it manually.
5. Run post-destroy validation.

The notebook requires manual destroy approval.
