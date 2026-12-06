resource "aws_route53_record" "heartbeat_alb_alias_record" {
  zone_id = data.aws_route53_zone.heartbeat_zone.zone_id
  name    = data.aws_acm_certificate.heartbeat_cert.domain
  type    = "A"

  alias {
    name                   = aws_lb.heartbeat_alb.dns_name
    zone_id                = aws_lb.heartbeat_alb.zone_id
    evaluate_target_health = true
  }
}