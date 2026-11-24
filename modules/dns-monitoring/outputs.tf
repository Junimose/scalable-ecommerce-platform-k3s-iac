output "log_group_name" {
  value = aws_cloudwatch_log_group.ecomerce-dev-logs.name
}

output "alarm_names" {
  value = [for a in aws_cloudwatch_metric_alarm.ecomerce-dev-alarms : a.alarm_name]
}

output "sns_topic_arn" {
  value = aws_sns_topic.ecomerce-dev-alerts.arn
}