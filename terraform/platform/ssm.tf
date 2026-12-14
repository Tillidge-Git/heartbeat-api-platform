removed {
  from = aws_ssm_parameter.heartbeat_api

  lifecycle {
    destroy = false
  }
}