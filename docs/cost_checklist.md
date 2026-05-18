# Cost Checklist

Review before `terraform apply`:

- Confirm `AWS_PROFILE=dev`.
- Confirm `aws_region` is the intended region.
- Confirm EventBridge Scheduler is disabled by default: `enable_schedule = false`.
- Kinesis uses 1 provisioned shard.
- Kinesis retention is 24 hours.
- Lambda memory and timeout are small.
- CloudWatch log retention is short.
- No VPC, NAT Gateway, EC2, RDS, Glue, Athena, API Gateway or Step Functions are created.
- Firehose buffering is configured for quick validation, not high-throughput optimization.
- Destroy the stack after study sessions if resources are no longer needed.

Potential cost sources:

- Kinesis Data Streams shard hours.
- Firehose ingestion and delivery.
- S3 storage and requests.
- Lambda invocations and duration.
- CloudWatch Logs ingestion and retention.
- SNS notifications.
- Secrets Manager secret storage.
