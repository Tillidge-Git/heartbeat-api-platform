resource "aws_kms_key" "heartbeat_ssm_cmk" {
  description             = "kms key for api key ssm parameter"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  tags = {
    Name = "heartbeat_ssm_cmk"
  }
  policy = jsonencode({
    Version = "2012-10-17"
    Id      = "key-default-1"
    Statement = [
      {
        Sid    = "EnableIAMUserPermissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        },
        Action   = "kms:*"
        Resource = "*"
      }
    ]
    }
  )
}

resource "aws_kms_alias" "heartbeat_ssm_cmk_alias" {
  name          = "alias/heartbeat-ssm-cmk"
  target_key_id = aws_kms_key.heartbeat_ssm_cmk.key_id
}