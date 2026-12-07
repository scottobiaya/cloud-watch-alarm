
resource "aws_sns_topic" "cpu_utilization" {
  name = "cpu-utilization-topic"
}

resource "aws_sns_topic_subscription" "cpu_updates_email_target" {
  topic_arn = aws_sns_topic.cpu_utilization.arn
  protocol  = "email"
  endpoint  = var.user_email
}


resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "EC2-CPU-Above-80"
  comparison_operator = "GreaterThanThreshold"

  evaluation_periods  = 1
  datapoints_to_alarm = 1

  metric_name = "CPUUtilization"
  namespace   = "AWS/EC2"
  period      = 300
  statistic   = "Average"

  threshold = 80

  alarm_description = "Alert when EC2 CPU utilization exceeds 80%"

  dimensions = {
    InstanceId = aws_instance.monitoring.id
  }

  alarm_actions = [
    aws_sns_topic.cpu_utilization.arn
  ]

  ok_actions = [
    aws_sns_topic.cpu_utilization.arn
  ]
}
