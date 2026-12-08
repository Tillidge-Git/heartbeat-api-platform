resource "aws_ssm_parameter" "heartbeat_api" {
  name        = "/heartbeat/api-key"
  description = "API key for Heartbeat"
  type        = "SecureString"
  value       = "ChangeMe"
  lifecycle {
    ignore_changes = [value]
  }

  tags = {
    Name = "heartbeat_api_key"
  }
}