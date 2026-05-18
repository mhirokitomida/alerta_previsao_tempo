output "aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}

output "aws_region" {
  value = var.aws_region
}

output "raw_bucket_name" {
  value = aws_s3_bucket.raw.bucket
}

output "kinesis_stream_name" {
  value = aws_kinesis_stream.weather.name
}

output "firehose_stream_name" {
  value = aws_kinesis_firehose_delivery_stream.raw_to_s3.name
}

output "producer_function_name" {
  value = aws_lambda_function.producer.function_name
}

output "alert_consumer_function_name" {
  value = aws_lambda_function.alert_consumer.function_name
}

output "sns_topic_arn" {
  value = aws_sns_topic.alerts.arn
}

output "tomorrow_secret_name" {
  value = aws_secretsmanager_secret.tomorrow_api_key.name
}

output "tomorrow_secret_arn" {
  value = aws_secretsmanager_secret.tomorrow_api_key.arn
}

output "scheduler_name" {
  value = aws_scheduler_schedule.producer.name
}

output "scheduler_state" {
  value = aws_scheduler_schedule.producer.state
}

output "producer_log_group_name" {
  value = aws_cloudwatch_log_group.producer.name
}

output "alert_consumer_log_group_name" {
  value = aws_cloudwatch_log_group.alert_consumer.name
}

output "firehose_log_group_name" {
  value = aws_cloudwatch_log_group.firehose.name
}
