resource "aws_security_group" "heartbeat_endpoint_sg" {
  description = "Security group for VPC endpoints"
  vpc_id      = aws_vpc.heartbeat_vpc.id
  tags = {
    Name = "heartbeat_endpoint_sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "heartbeat_endpoint_sg_ingress_rule" {
  security_group_id = aws_security_group.heartbeat_endpoint_sg.id
  description       = "Ingress rule for endpoint sg allowing HTTPS from VPC CIDR only."

  cidr_ipv4   = aws_vpc.heartbeat_vpc.cidr_block
  from_port   = 443
  ip_protocol = "tcp"
  to_port     = 443

  tags = {
    Name = "heartbeat_ep_sg_ingress_rule"
  }
}

######

resource "aws_security_group" "heartbeat_alb_sg" {
  description = "Security group for heartbeat ALB"
  vpc_id      = aws_vpc.heartbeat_vpc.id
  tags = {
    Name = "heartbeat_alb_sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "heartbeat_alb_sg_ingress_rule" {
  security_group_id = aws_security_group.heartbeat_alb_sg.id
  description       = "Ingress rule for ALB sg allowing HTTPS."

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 443
  ip_protocol = "tcp"
  to_port     = 443

  tags = {
    Name = "heartbeat_alb_sg_ingress_rule"
  }
}


resource "aws_vpc_security_group_egress_rule" "heartbeat_alb_egress_rule" {
  security_group_id            = aws_security_group.heartbeat_alb_sg.id
  description                  = "Egress rule for alb to app"
  referenced_security_group_id = aws_security_group.heartbeat_app_sg.id

  from_port   = 8000
  ip_protocol = "tcp"
  to_port     = 8000

  tags = {
    Name = "heartbeat_alb_egress_rule"
  }
}

######

resource "aws_security_group" "heartbeat_app_sg" {
  description = "Security group for heartbeat app instance"
  vpc_id      = aws_vpc.heartbeat_vpc.id
  tags = {
    Name = "heartbeat_app_sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "heartbeat_app_sg_ingress_rule" {
  security_group_id            = aws_security_group.heartbeat_app_sg.id
  description                  = "Ingress rule for app from ALB"
  referenced_security_group_id = aws_security_group.heartbeat_alb_sg.id

  from_port   = 8000
  ip_protocol = "tcp"
  to_port     = 8000

  tags = {
    Name = "heartbeat_app_sg_ingress_rule"
  }
}


resource "aws_vpc_security_group_egress_rule" "heartbeat_app_ssm_egress_rule" {
  security_group_id            = aws_security_group.heartbeat_app_sg.id
  description                  = "Egress rule for app to ssm endpoint"
  referenced_security_group_id = aws_security_group.heartbeat_endpoint_sg.id

  from_port   = 443
  ip_protocol = "tcp"
  to_port     = 443

  tags = {
    Name = "heartbeat_app_ssm_egress_rule"
  }
}

resource "aws_vpc_security_group_egress_rule" "heartbeat_app_s3_egress_rule" {
  security_group_id = aws_security_group.heartbeat_app_sg.id
  description       = "Egress rule for app to s3 prefix list"
  prefix_list_id    = aws_vpc_endpoint.heartbeat_s3_ep.prefix_list_id

  from_port   = 443
  ip_protocol = "tcp"
  to_port     = 443

  tags = {
    Name = "heartbeat_app_s3_egress_rule"
  }
}

resource "aws_vpc_security_group_egress_rule" "heartbeat_app_dynamodb_egress_rule" {
  security_group_id = aws_security_group.heartbeat_app_sg.id
  description       = "Egress rule for app to dynamodb prefix list"
  prefix_list_id    = aws_vpc_endpoint.heartbeat_dynamodb_ep.prefix_list_id

  from_port   = 443
  ip_protocol = "tcp"
  to_port     = 443

  tags = {
    Name = "heartbeat_app_dynamodb_egress_rule"
  }
}