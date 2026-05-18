resource "aws_secretsmanager_secret" "tomorrow_api_key" {
  name                    = local.tomorrow_secret_name
  description             = "Tomorrow.io API key for ${local.name_prefix}. Secret value is inserted outside Terraform."
  recovery_window_in_days = 0
}
