resource "aws_s3_bucket" "alb_logs_bucket" {
  #checkov:skip=CKV_AWS_21:Skipping versioning on logs bucket log file wrote once never overwritten
  bucket        = "heartbeat-alb-logs-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
}


resource "aws_s3_bucket_server_side_encryption_configuration" "alb_logs_bucket_encryption" {
  bucket = aws_s3_bucket.alb_logs_bucket.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "alb_logs_bucket_public_access_block" {
  bucket                  = aws_s3_bucket.alb_logs_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "alb_logs_bucket_policy" {
  bucket = aws_s3_bucket.alb_logs_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "AllowLogsFromALB"
        Principal = {
        Service = "logdelivery.elasticloadbalancing.amazonaws.com" }
        Effect   = "Allow"
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.alb_logs_bucket.arn}/alb/AWSLogs/${data.aws_caller_identity.current.account_id}/*"
      }
    ]
  })
}
    