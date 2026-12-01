resource "aws_dynamodb_table" "heartbeat_ping_table" {
  #checkov:skip=CKV_AWS_119:table holds low-sensitivity operational data only, and the default AWS-owned encryption is enough. Plan would be to use CMK the moment the table held customer or regulated data. Improvment logged for V1.1
  name         = "heartbeat_ping_table"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "machine_id"
  attribute {
    name = "machine_id"
    type = "S"
  }
  point_in_time_recovery {
    enabled = true
  }

  tags = {
    Name = "heartbeat_ping_table"
  }
}