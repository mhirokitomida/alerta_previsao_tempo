# Architecture

## Flow

```text
EventBridge Scheduler -> Lambda Producer -> Kinesis Data Streams

Kinesis Data Streams -> Firehose -> S3 raw JSON Lines
Kinesis Data Streams -> Lambda Alert Consumer -> SNS
```

## Components

- EventBridge Scheduler invokes the Producer every 3 minutes when enabled. It is `DISABLED` by default.
- Lambda Producer calls Tomorrow.io realtime weather API, normalizes the payload, keeps `raw_response`, and writes JSON Lines to Kinesis.
- Kinesis Data Streams uses 1 provisioned shard and 24 hour retention.
- Firehose reads from Kinesis and writes raw records to S3 under `raw/tomorrow/`.
- Lambda Alert Consumer reads Kinesis records, evaluates threshold environment variables, and publishes SNS alerts only when enabled and violated.
- SNS topic is created by Terraform. Email subscriptions are requested after apply by local script.
- Secrets Manager secret metadata is created by Terraform. The secret value is inserted later and is not stored in Terraform state.

## Terraform Layout

- `infra/versions.tf`: Terraform and provider constraints.
- `infra/providers.tf`: AWS provider using `aws_profile` and `aws_region`.
- `infra/variables.tf`: inputs and defaults.
- `infra/locals.tf`: names and shared tags.
- `infra/s3.tf`: private raw bucket.
- `infra/kinesis.tf`: Kinesis stream.
- `infra/firehose.tf`: Firehose delivery to S3.
- `infra/lambda.tf`: Lambda functions and Kinesis event source mapping.
- `infra/eventbridge.tf`: disabled Scheduler.
- `infra/sns.tf`: SNS topic.
- `infra/secrets.tf`: Secrets Manager metadata.
- `infra/iam.tf`: least-privilege IAM roles and policies.
- `infra/outputs.tf`: outputs used by notebooks and scripts.

## Destroy Behavior

The raw S3 bucket uses `force_destroy = true` so `terraform destroy` can remove study data written by Firehose. Review this before running destroy in any non-study environment.
