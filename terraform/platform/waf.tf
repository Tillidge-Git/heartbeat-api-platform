resource "aws_wafv2_web_acl" "heartbeat_waf" {
  name  = "heartbeat-waf"
  scope = "REGIONAL"
  default_action {
    block {}
  }
  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "heartbeat-waf-metrics"
    sampled_requests_enabled   = false
  }

  tags = {
    Name = "heartbeat_waf"
  }

  rule {
    name     = "waf-rate-limit-rule"
    priority = 1
    action {
      block {}
    }
    statement {
      rate_based_statement {
        limit                 = 10
        evaluation_window_sec = 300
        aggregate_key_type    = "IP"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "heartbeat-waf-rate-limit-rule-metrics"
      sampled_requests_enabled   = false
    }

  }

  rule {
    name     = "waf-managed-iprep_rule"
    priority = 2
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesAmazonIpReputationList"
        vendor_name = "AWS"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "heartbeat-waf-managed-iprep_rule-metrics"
      sampled_requests_enabled   = false
    }
  }
  rule {
    name     = "waf-managed-badinput-rule"
    priority = 3
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "heartbeat-waf-managed-badinput-rule-metrics"
      sampled_requests_enabled   = false
    }
  }
  rule {
    name     = "waf-managed-commonrule"
    priority = 4
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "heartbeat-waf-managed-common-rule-metrics"
      sampled_requests_enabled   = false
    }
  }

  rule {
    name     = "allow-endpoint-rule"
    priority = 5
    action {
      allow {}
    }
    statement {
      or_statement {
        statement {
          and_statement {
            statement {
              byte_match_statement {
                positional_constraint = "EXACTLY"
                search_string         = "POST"

                field_to_match {
                  method {}
                }
                text_transformation {
                  priority = 0
                  type     = "NONE"
                }
              }
            }
            statement {
              byte_match_statement {
                positional_constraint = "EXACTLY"
                search_string         = "/ping"

                field_to_match {
                  uri_path {}
                }

                text_transformation {
                  priority = 0
                  type     = "NONE"
                }
              }
            }
          }
        }
        statement {
          and_statement {

            statement {
              byte_match_statement {
                positional_constraint = "EXACTLY"
                search_string         = "GET"
                field_to_match {
                  method {}
                }

                text_transformation {
                  priority = 0
                  type     = "NONE"
                }
              }
            }
            statement {
              byte_match_statement {
                positional_constraint = "EXACTLY"
                search_string         = "/health"

                field_to_match {
                  uri_path {}
                }
                text_transformation {
                  priority = 0
                  type     = "NONE"
                }
              }
            }
          }
        }
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "heartbeat-waf-allow-endpoint-rule-metrics"
      sampled_requests_enabled   = false
    }
  }
}

resource "aws_wafv2_web_acl_association" "heartbeat_waf_association" {
  resource_arn = aws_lb.heartbeat_alb.arn
  web_acl_arn  = aws_wafv2_web_acl.heartbeat_waf.arn
}

resource "aws_wafv2_web_acl_logging_configuration" "waf_logging_config" {
  log_destination_configs = [aws_cloudwatch_log_group.heartbeat_waf_log_group.arn]
  resource_arn            = aws_wafv2_web_acl.heartbeat_waf.arn
  redacted_fields {
    single_header {
      name = "x-api-key"
    }
  }
}