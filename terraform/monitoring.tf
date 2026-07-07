# =============================================================================
# Monitoring & Logging
# =============================================================================
# Live monitoring stack:
#   SNS Topic  : acme-alerts
#   Alarms     : HighCPUAlarm, LowDiskSpaceAlarm, InstanceStatusFailureAlarm
#   CW Metrics : EC2 CPU, CWAgent disk_used_percent, EC2 status checks
#   CW Logs    : /acme/system, /acme/nginx/access, /acme/nginx/error, /acme/application
#   Retention  : 30 days
#
# CloudWatch Agent config is deployed on-instance at:
#   /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.d/
# =============================================================================

# -----------------------------------------------------------------------------
# CloudWatch Log Groups (30-day retention)
# -----------------------------------------------------------------------------
# terraform import aws_cloudwatch_log_group.system /acme/system
# terraform import aws_cloudwatch_log_group.nginx_access /acme/nginx/access
# terraform import aws_cloudwatch_log_group.nginx_error /acme/nginx/error
# terraform import aws_cloudwatch_log_group.application /acme/application

resource "aws_cloudwatch_log_group" "system" {
  name              = "/acme/system"
  retention_in_days = var.cloudwatch_log_retention_days
}

resource "aws_cloudwatch_log_group" "nginx_access" {
  name              = "/acme/nginx/access"
  retention_in_days = var.cloudwatch_log_retention_days
}

resource "aws_cloudwatch_log_group" "nginx_error" {
  name              = "/acme/nginx/error"
  retention_in_days = var.cloudwatch_log_retention_days
}

resource "aws_cloudwatch_log_group" "application" {
  name              = "/acme/application"
  retention_in_days = var.cloudwatch_log_retention_days
}

# -----------------------------------------------------------------------------
# SNS Alert Topic
# -----------------------------------------------------------------------------
# terraform import aws_sns_topic.alerts arn:aws:sns:ap-south-1:792612172631:acme-alerts

resource "aws_sns_topic" "alerts" {
  name = "acme-alerts"
}

# terraform import aws_sns_topic_subscription.email arn:aws:sns:ap-south-1:792612172631:acme-alerts:4d2c952b-f1f6-4aa3-90b4-9d77967f74e5

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.sns_alert_email
}

# -----------------------------------------------------------------------------
# CloudWatch Alarms
# -----------------------------------------------------------------------------

# terraform import aws_cloudwatch_metric_alarm.high_cpu HighCPUAlarm

resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "HighCPUAlarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = var.alarm_cpu_threshold
  alarm_description   = "Triggers when EC2 CPU exceeds ${var.alarm_cpu_threshold}%"
  treat_missing_data  = "missing"

  dimensions = {
    InstanceId = aws_instance.app.id
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
}

# terraform import aws_cloudwatch_metric_alarm.low_disk LowDiskSpaceAlarm

resource "aws_cloudwatch_metric_alarm" "low_disk" {
  alarm_name          = "LowDiskSpaceAlarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "disk_used_percent"
  namespace           = "CWAgent"
  period              = 300
  statistic           = "Average"
  threshold           = var.alarm_disk_threshold
  alarm_description   = "Triggers when root disk usage exceeds ${var.alarm_disk_threshold}%"
  treat_missing_data  = "missing"

  dimensions = merge(
    var.cwagent_disk_dimensions,
    { InstanceId = aws_instance.app.id }
  )

  alarm_actions = [aws_sns_topic.alerts.arn]
}

# terraform import aws_cloudwatch_metric_alarm.instance_status InstanceStatusFailureAlarm

resource "aws_cloudwatch_metric_alarm" "instance_status" {
  alarm_name          = "InstanceStatusFailureAlarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "StatusCheckFailed_System"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Maximum"
  threshold           = 1
  alarm_description   = "Triggers when EC2 system status check fails"
  treat_missing_data  = "missing"

  dimensions = {
    InstanceId = aws_instance.app.id
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
}

# -----------------------------------------------------------------------------
# CloudWatch Agent metrics collected on-instance (reference):
#   mem_used_percent   — memory utilisation
#   disk_used_percent  — root filesystem (/)
#   CPUUtilization     — native EC2 metric (no agent required)
# -----------------------------------------------------------------------------
