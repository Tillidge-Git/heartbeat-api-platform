resource "aws_ssm_parameter" "heartbeat_api" {
  #checkov:skip=CKV_AWS_337: Logged as a skip for now, will create cmk in later PR.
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