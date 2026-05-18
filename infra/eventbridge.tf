resource "aws_scheduler_schedule" "producer" {
  name                = local.scheduler_name
  description         = "Invokes the weather Producer Lambda every 3 minutes when enabled."
  schedule_expression = var.schedule_expression
  state               = var.enable_schedule ? "ENABLED" : "DISABLED"

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = aws_lambda_function.producer.arn
    role_arn = aws_iam_role.scheduler.arn
    input = jsonencode({
      source = "eventbridge-scheduler"
    })
  }

  depends_on = [aws_iam_role_policy.scheduler]
}

resource "aws_lambda_permission" "allow_scheduler" {
  statement_id  = "AllowExecutionFromEventBridgeScheduler"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.producer.function_name
  principal     = "scheduler.amazonaws.com"
  source_arn    = aws_scheduler_schedule.producer.arn
}
