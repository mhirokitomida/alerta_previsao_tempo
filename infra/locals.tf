data "aws_caller_identity" "current" {}

locals {
  name_prefix = "${var.project_name}-${var.environment}"

  producer_function_name       = "${local.name_prefix}-producer"
  alert_consumer_function_name = "${local.name_prefix}-alert-consumer"
  kinesis_stream_name          = "${local.name_prefix}-weather-stream"
  firehose_stream_name         = "${local.name_prefix}-raw-firehose"
  scheduler_name               = "${local.name_prefix}-producer-every-3-minutes"
  sns_topic_name               = "${local.name_prefix}-alerts"
  tomorrow_secret_name         = "${local.name_prefix}/tomorrow-api-key"
  raw_bucket_name              = "${local.name_prefix}-${data.aws_caller_identity.current.account_id}-${var.aws_region}-raw"

  producer_zip_path       = "${path.module}/../build/producer.zip"
  alert_consumer_zip_path = "${path.module}/../build/alert_consumer.zip"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
