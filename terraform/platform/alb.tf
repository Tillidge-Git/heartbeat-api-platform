resource "aws_lb" "heartbeat_alb" {
  #checkov:skip=CKV_AWS_150:Ephemeral ALB, torn down after each test session and recreated from IaC; deletion protection would block terraform destroy.
  #checkov:skip=CKV2_AWS_76:Covered by AWSManagedRulesKnownBadInputsRuleSet in heartbeat_waf (associated with this ALB); the app does not use Java.
  name                       = "heartbeat-alb"
  internal                   = false
  drop_invalid_header_fields = true
  desync_mitigation_mode     = "strictest"
  load_balancer_type         = "application"
  subnets                    = [aws_subnet.heartbeat_pub_sub_A.id, aws_subnet.heartbeat_pub_sub_B.id]
  security_groups            = [aws_security_group.heartbeat_alb_sg.id]
  access_logs {
    bucket  = aws_s3_bucket.alb_logs_bucket.id
    prefix  = "alb"
    enabled = true
  }

  depends_on = [aws_s3_bucket_policy.alb_logs_bucket_policy]

  tags = {
    Name = "heartbeat_alb"
  }
}

resource "aws_lb_listener" "heartbeat_alb_listener" {
  load_balancer_arn = aws_lb.heartbeat_alb.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-3-PQ-2025-09"
  certificate_arn   = data.aws_acm_certificate.heartbeat_cert.arn
  tags = {
    Name = "heartbeat_alb_listener"
  }

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.heartbeat_alb_target_group.arn
  }
}

resource "aws_lb_target_group" "heartbeat_alb_target_group" {
  name        = "heartbeat-alb-target-group"
  target_type = "instance"
  port        = 8000
  protocol    = "HTTP"
  vpc_id      = aws_vpc.heartbeat_vpc.id

  health_check {
    path                = "/health"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }

  tags = {
    Name = "heartbeat_alb_target_group"
  }
}