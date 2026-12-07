output "vpc_id" {
  value = aws_vpc.monitoring_vpc.id
}

output "public_subnet_id" {
  value = aws_subnet.monitoring_public.id
}

output "ec2_instance_id" {
  value = aws_instance.monitoring.id
}

output "ec2_public_ip" {
  value = aws_instance.monitoring.public_ip
}

output "sns_topic_arn" {
  value = aws_sns_topic.cpu_utilization.arn
}

output "cloudwatch_alarm_name" {
  value = aws_cloudwatch_metric_alarm.high_cpu.alarm_name
}