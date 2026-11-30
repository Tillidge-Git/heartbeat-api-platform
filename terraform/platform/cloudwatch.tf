resource "aws_cloudwatch_log_group" "heartbeat_flowlogs_log_group" {
  name              = "/heartbeat/vpc-flow-logs"
  retention_in_days = 30
  tags = {
    Name = "heartbeat_flowlogs_log_group"
  }
}