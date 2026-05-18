variable "aws_profile" {
  description = "Local AWS CLI profile used by Terraform."
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Short project name used in resource names."
  type        = string
  default     = "alerta-previsao-tempo"
}

variable "environment" {
  description = "Environment name for resource names and tags."
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Tomorrow.io realtime API location."
  type        = string
  default     = "-23.55052,-46.633308"
}

variable "units" {
  description = "Tomorrow.io units."
  type        = string
  default     = "metric"
}

variable "request_timeout_seconds" {
  description = "Timeout used by the Producer Lambda when calling Tomorrow.io."
  type        = number
  default     = 15
}

variable "enable_schedule" {
  description = "When true, enables the EventBridge Scheduler schedule."
  type        = bool
  default     = false
}

variable "schedule_expression" {
  description = "EventBridge Scheduler expression for the Producer Lambda."
  type        = string
  default     = "rate(3 minutes)"
}

variable "log_retention_days" {
  description = "CloudWatch Logs retention in days."
  type        = number
  default     = 7
}

variable "enable_alerts" {
  description = "When true, Alert Consumer publishes matching alerts to SNS."
  type        = bool
  default     = false
}

variable "temp_c_max" {
  type    = number
  default = 35
}

variable "humidity_max" {
  type    = number
  default = 90
}

variable "wind_speed_max" {
  type    = number
  default = 15
}

variable "wind_gust_max" {
  type    = number
  default = 20
}

variable "precipitation_probability_max" {
  type    = number
  default = 80
}

variable "precipitation_intensity_max" {
  type    = number
  default = 10
}

variable "rain_intensity_max" {
  type    = number
  default = 10
}

variable "uv_index_max" {
  type    = number
  default = 8
}
