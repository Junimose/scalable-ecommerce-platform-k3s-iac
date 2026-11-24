locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
  }

  instance_alarms = {
    for name, id in var.instance_ids : "${name}-cpu" => {
      namespace           = "AWS/EC2"
      metric_name         = "CPUUtilization"
      statistic           = "Average"
      comparison_operator = "GreaterThanThreshold"
      threshold           = var.cpu_alarm_threshold
      dimensions          = tomap({ InstanceId = id })
    }
  }

  alb_alarms = {
    "alb-5xx" = {
      namespace           = "AWS/ApplicationELB"
      metric_name         = "HTTPCode_ELB_5XX_Count"
      statistic           = "Sum"
      comparison_operator = "GreaterThanThreshold"
      threshold           = var.alb_5xx_threshold
      dimensions          = tomap({ LoadBalancer = var.alb_arn_suffix })
    }
    "alb-unhealthy-hosts" = {
      namespace           = "AWS/ApplicationELB"
      metric_name         = "UnHealthyHostCount"
      statistic           = "Average"
      comparison_operator = "GreaterThanThreshold"
      threshold           = var.unhealthy_host_threshold
      dimensions = tomap({
        LoadBalancer = var.alb_arn_suffix
        TargetGroup  = var.target_group_arn_suffix
      })
    }
  }

  alarms = merge(local.instance_alarms, local.alb_alarms)

  # Empty set when no email is configured, so no subscription is created
  alert_emails = var.alert_email != "" ? toset([var.alert_email]) : toset([])
}

# ---------------- SNS (alarm notifications) ----------------
resource "aws_sns_topic" "ecomerce-dev-alerts" {
  name = "${var.project_name}-alerts"

  tags = merge(local.common_tags, { Name = "${var.project_name}-alerts" })
}

resource "aws_sns_topic_subscription" "ecomerce-dev-alerts-email" {
  for_each = local.alert_emails

  topic_arn = aws_sns_topic.ecomerce-dev-alerts.arn
  protocol  = "email"
  endpoint  = each.value
}

# ---------------- CloudWatch ----------------
resource "aws_cloudwatch_log_group" "ecomerce-dev-logs" {
  name              = "${var.project_name}-logs"
  retention_in_days = var.log_retention_days

  tags = merge(local.common_tags, { Name = "${var.project_name}-logs" })
}

resource "aws_cloudwatch_metric_alarm" "ecomerce-dev-alarms" {
  for_each = local.alarms

  alarm_name          = "${var.project_name}-alarms-${each.key}"
  namespace           = each.value.namespace
  metric_name         = each.value.metric_name
  statistic           = each.value.statistic
  comparison_operator = each.value.comparison_operator
  threshold           = each.value.threshold
  dimensions          = each.value.dimensions
  evaluation_periods  = var.alarm_evaluation_periods
  period              = var.alarm_period
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.ecomerce-dev-alerts.arn]
  ok_actions          = [aws_sns_topic.ecomerce-dev-alerts.arn]

  tags = merge(local.common_tags, { Name = "${var.project_name}-alarms-${each.key}" })
}