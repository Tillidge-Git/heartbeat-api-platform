resource "aws_sns_topic" "heartbeat_alerting" {
  #checkov:skip=CKV_AWS_26:AWS managed encryption not compatible with cloudwatch sender so skipping sns encryption CMK planned.
  name = "heartbeat_app_alerts_topic"
}

