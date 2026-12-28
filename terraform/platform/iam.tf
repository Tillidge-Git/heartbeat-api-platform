resource "aws_iam_role" "flow_logs_role" {
  name = "heartbeat_vpc_flow_logs_role"
  tags = {
    Name = "heartbeat_vpc_flow_logs_role"
  }
  permissions_boundary = data.aws_iam_policy.boundary.arn
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id

          }
          ArnLike = {
            "aws:SourceArn" = "arn:aws:ec2:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:vpc-flow-log/*"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "flow_logs_role_policy" {
  name = "heartbeat_flow_logs_role_policy"
  role = aws_iam_role.flow_logs_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "flowlogpermissions"
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents", "logs:DescribeLogStreams", "logs:DescribeLogGroups"]
        Resource = "${aws_cloudwatch_log_group.heartbeat_flowlogs_log_group.arn}:*"
      }

    ]
  })
}
#####################################

resource "aws_iam_role" "ec2_app_instance_role" {
  name                 = "heartbeat_ec2_app_instance_role"
  permissions_boundary = data.aws_iam_policy.boundary.arn
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
  tags = {
    Name = "heartbeat_ec2_app_instance_role"
  }
}

resource "aws_iam_role_policy" "ec2_app_instance_role_policy" {
  #checkov:skip=CKV_AWS_355:Session Manager ssmmessages actions do not support resource-level permissions; AWS minimum Session Manager policy uses *; capped by permissions boundary.
  #checkov:skip=CKV_AWS_290:Session Manager ssmmessages actions do not support resource-level permissions; AWS minimum Session Manager policy uses *; capped by permissions boundary.
  name = "heartbeat_ec2_app_instance_role_policy"
  role = aws_iam_role.ec2_app_instance_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "dynamodbpermissions"
        Effect   = "Allow"
        Action   = ["dynamodb:PutItem"]
        Resource = aws_dynamodb_table.heartbeat_ping_table.arn
      },
      {
        Sid      = "S3packagepermissions"
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = "arn:aws:s3:::heartbeat-app-package-109169735495/heartbeat-app.tar.gz"
      },
      {
        Sid      = "SSMparameterpermissions"
        Effect   = "Allow"
        Action   = ["ssm:GetParameter"]
        Resource = "arn:aws:ssm:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:parameter/heartbeat/api-key"
      },
      {
        Sid      = "KMSpermissions"
        Effect   = "Allow"
        Action   = ["kms:Decrypt"]
        Resource = data.aws_kms_alias.ssm_cmk_alias.target_key_arn
      },
      {
        Sid    = "SessionManagerpermissions"
        Effect = "Allow"
        Action = ["ssm:UpdateInstanceInformation", "ssmmessages:CreateControlChannel", "ssmmessages:CreateDataChannel",
        "ssmmessages:OpenControlChannel", "ssmmessages:OpenDataChannel"]
        Resource = "*"
      },
      {
        Sid      = "Cloudwatchlogspermissions"
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:log-group:/heartbeat*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "app_instance_profile" {
  name = "heartbeat_app_instance_profile"
  role = aws_iam_role.ec2_app_instance_role.name
}