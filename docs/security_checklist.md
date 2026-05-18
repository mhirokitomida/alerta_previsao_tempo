# Security Checklist

Review before `terraform apply`:

- Do not put `TOMORROW_API_KEY` in Terraform variables, `.tfvars`, outputs or notebooks.
- Store the Tomorrow.io API key only through `scripts/set_tomorrow_secret.ps1` or an equivalent local command.
- Keep `.env` and `.secrets` out of Git.
- Confirm S3 Block Public Access is enabled.
- Confirm the S3 bucket is private.
- Confirm Kinesis Data Streams server-side encryption is enabled with KMS.
- Confirm IAM policies are scoped to project resources.
- Confirm EventBridge Scheduler is disabled unless intentionally enabled.
- Confirm SNS email subscriptions are expected and manually confirmed by recipients.
- Do not print AWS credentials, API keys or secret values.

IAM scope summary:

- Producer Lambda can read only the project Tomorrow.io secret and write to the project Kinesis stream.
- Alert Consumer Lambda can read only the project Kinesis stream and publish only to the project SNS topic.
- Firehose can read only the project Kinesis stream and write only to the project S3 bucket.
- Scheduler can invoke only the project Producer Lambda.
