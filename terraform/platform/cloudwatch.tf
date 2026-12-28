resource "aws_cloudwatch_log_group" "heartbeat_flowlogs_log_group" {
  #checkov:skip=CKV_AWS_158:Cloudwatch log groups encrypted at rest and no secrets stored, chosen to leave this as a later upgrade.
  name              = "/heartbeat/vpc-flow-logs"
  retention_in_days = 365
  tags = {
    Name = "heartbeat_flowlogs_log_group"
  }
}

resource "aws_cloudwatch_log_group" "heartbeat_waf_log_group" {
  #checkov:skip=CKV_AWS_158:Cloudwatch log groups encrypted at rest and no secrets stored, chosen to leave this as a later upgrade.
  name              = "aws-waf-logs-heartbeat"
  retention_in_days = 365
  tags = {
    Name = "heartbeat_waf_log_group"
  }
}


resource "aws_cloudwatch_metric_alarm" "host_count_alarm" {
  alarm_name        = "heartbeat_hostcount_alarm"
  alarm_description = "Alarm to trigger for less than min 2 hosts"

  namespace   = "AWS/ApplicationELB"
  metric_name = "HealthyHostCount"

  dimensions = {
    LoadBalancer = aws_lb.heartbeat_alb.arn_suffix
    TargetGroup  = aws_lb_target_group.heartbeat_alb_target_group.arn_suffix
  }

  statistic           = "Minimum"
  period              = 60
  evaluation_periods  = 2
  comparison_operator = "LessThanThreshold"
  threshold           = 2

  treat_missing_data = "breaching"

  alarm_actions = [aws_sns_topic.heartbeat_alerting.arn]
}

resource "aws_cloudwatch_metric_alarm" "host_count_alarm_ZERO" {
  alarm_name        = "heartbeat_hostcount_ZERO_alarm"
  alarm_description = "Alarm to trigger for 0 hosts"

  namespace   = "AWS/ApplicationELB"
  metric_name = "HealthyHostCount"

  dimensions = {
    LoadBalancer = aws_lb.heartbeat_alb.arn_suffix
    TargetGroup  = aws_lb_target_group.heartbeat_alb_target_group.arn_suffix
  }

  statistic           = "Minimum"
  period              = 60
  evaluation_periods  = 2
  comparison_operator = "LessThanOrEqualToThreshold"
  threshold           = 0

  treat_missing_data = "breaching"

  alarm_actions = [aws_sns_topic.heartbeat_alerting.arn]
}


resource "aws_cloudwatch_metric_alarm" "response_time_alarm" {
  alarm_name        = "heartbeat_response_time_alarm"
  alarm_description = "Alarm to trigger for slow responses from host"

  namespace   = "AWS/ApplicationELB"
  metric_name = "TargetResponseTime"

  dimensions = {
    LoadBalancer = aws_lb.heartbeat_alb.arn_suffix
    TargetGroup  = aws_lb_target_group.heartbeat_alb_target_group.arn_suffix
  }

  extended_statistic  = "p99"
  period              = 60
  evaluation_periods  = 2
  comparison_operator = "GreaterThanThreshold"
  threshold           = 5

  treat_missing_data = "ignore"

  alarm_actions = [aws_sns_topic.heartbeat_alerting.arn]
}


resource "aws_cloudwatch_metric_alarm" "waf_block_alarm" {
  alarm_name        = "heartbeat_waf_block_alarm"
  alarm_description = "Alarm to trigger for irregular blocks by WAF"

  namespace   = "AWS/WAFV2"
  metric_name = "BlockedRequests"

  dimensions = {
    WebACL = "heartbeat-waf-metrics"
    Region = "eu-west-2"
    Rule   = "ALL"
  }

  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 2
  comparison_operator = "GreaterThanThreshold"
  threshold           = 10

  treat_missing_data = "notBreaching"

  alarm_actions = [aws_sns_topic.heartbeat_alerting.arn]
}

resource "aws_cloudwatch_metric_alarm" "asg_desmax_alarm" {
  alarm_name        = "heartbeat_asg_desmax_alarm"
  alarm_description = "Alarm to trigger once desired max count for asg reached"

  namespace   = "AWS/AutoScaling"
  metric_name = "GroupDesiredCapacity"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.heartbeat_asg.name
  }

  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 2
  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = 5

  treat_missing_data = "notBreaching"

  alarm_actions = [aws_sns_topic.heartbeat_alerting.arn]
}