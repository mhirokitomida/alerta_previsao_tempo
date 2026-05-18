resource "aws_sns_topic" "alerts" {
  name = local.sns_topic_name
}
