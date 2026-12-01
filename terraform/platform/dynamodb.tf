resource "aws_dynamodb_table" "heartbeat_ping_table" {
  name         = "heartbeat_ping_table"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "machine_id"
  attribute {
    name = "machine_id"
    type = "S"
  }

  tags = {
    Name = "heartbeat_ping_table"
  }
}