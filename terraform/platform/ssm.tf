resource "aws_ssm_parameter" "heartbeat_api" {
  name             = "/heartbeat/api-key"
  description      = "API key for Heartbeat"
  type             = "SecureString"
  key_id           = data.aws_kms_alias.ssm_cmk_alias.target_key_arn
  value_wo         = "ChangeMe"
  value_wo_version = 1


  tags = {
    Name = "heartbeat_api_key"
  }
}