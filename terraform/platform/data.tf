data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_iam_policy" "boundary" {
  name = "iam-role-boundary-policy"
}
data "aws_acm_certificate" "heartbeat_cert" {
  domain   = "tillidge-heartbeat.click"
  statuses = ["ISSUED"]
}
data "aws_route53_zone" "heartbeat_zone" {
  name         = "tillidge-heartbeat.click"
  private_zone = false
}
data "aws_kms_alias" "ssm_cmk_alias" {
  name = "alias/heartbeat-ssm-cmk"
}

data "aws_ssm_parameter" "app_instance_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}