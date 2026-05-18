resource "aws_cloudwatch_log_group" "producer" {
  name              = "/aws/lambda/${local.producer_function_name}"
  retention_in_days = var.log_retention_days
}

resource "aws_cloudwatch_log_group" "alert_consumer" {
  name              = "/aws/lambda/${local.alert_consumer_function_name}"
  retention_in_days = var.log_retention_days
}

resource "aws_lambda_function" "producer" {
  function_name    = local.producer_function_name
  role             = aws_iam_role.producer_lambda.arn
  handler          = "lambda_function.lambda_handler"
  runtime          = "python3.12"
  filename         = local.producer_zip_path
  source_code_hash = filebase64sha256(local.producer_zip_path)
  timeout          = 30
  memory_size      = 128

  environment {
    variables = {
      LOCATION                = var.location
      UNITS                   = var.units
      REQUEST_TIMEOUT_SECONDS = tostring(var.request_timeout_seconds)
      KINESIS_STREAM_NAME     = aws_kinesis_stream.weather.name
      TOMORROW_SECRET_NAME    = aws_secretsmanager_secret.tomorrow_api_key.name
    }
  }

  depends_on = [
    aws_cloudwatch_log_group.producer,
    aws_iam_role_policy.producer_lambda
  ]
}

resource "aws_lambda_function" "alert_consumer" {
  function_name    = local.alert_consumer_function_name
  role             = aws_iam_role.alert_consumer_lambda.arn
  handler          = "lambda_function.lambda_handler"
  runtime          = "python3.12"
  filename         = local.alert_consumer_zip_path
  source_code_hash = filebase64sha256(local.alert_consumer_zip_path)
  timeout          = 30
  memory_size      = 128

  environment {
    variables = {
      ENABLE_ALERTS                 = tostring(var.enable_alerts)
      TEMP_C_MAX                    = tostring(var.temp_c_max)
      HUMIDITY_MAX                  = tostring(var.humidity_max)
      WIND_SPEED_MAX                = tostring(var.wind_speed_max)
      WIND_GUST_MAX                 = tostring(var.wind_gust_max)
      PRECIPITATION_PROBABILITY_MAX = tostring(var.precipitation_probability_max)
      PRECIPITATION_INTENSITY_MAX   = tostring(var.precipitation_intensity_max)
      RAIN_INTENSITY_MAX            = tostring(var.rain_intensity_max)
      UV_INDEX_MAX                  = tostring(var.uv_index_max)
      SNS_TOPIC_ARN                 = aws_sns_topic.alerts.arn
    }
  }

  depends_on = [
    aws_cloudwatch_log_group.alert_consumer,
    aws_iam_role_policy.alert_consumer_lambda
  ]
}

resource "aws_lambda_event_source_mapping" "alert_consumer_kinesis" {
  event_source_arn  = aws_kinesis_stream.weather.arn
  function_name     = aws_lambda_function.alert_consumer.arn
  starting_position = "LATEST"
  batch_size        = 10
  enabled           = true
}
