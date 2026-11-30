resource "aws_cloudwatch_log_group" "heartbeat_flowlogs_log_group" {
  #checkov:skip=CKV_AWS_158:Cloudwatch log groups encrypted at rest and no secrets stored, chosen to leave this as a later upgrade.
  name              = "/heartbeat/vpc-flow-logs"
  retention_in_days = 365
  tags = {
    Name = "heartbeat_flowlogs_log_group"
  }
}