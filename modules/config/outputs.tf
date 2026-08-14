output "sns_topic_arn" {
  value = aws_sns_topic.config.arn
}

output "recorder_name" {
  value = aws_config_configuration_recorder.this.name
}
