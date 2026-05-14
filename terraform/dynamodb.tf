resource "aws_dynamodb_table" "users" {
  name = "${var.project_name}-users"
  billing_mode = "PAY_PER_REQUEST"
  hash_key = "phone"
  attribute { name = "phone"; type = "S" }
  ttl { attribute_name = "ttl"; enabled = true }
  point_in_time_recovery { enabled = true }
  tags = { Name = "${var.project_name}-users" }
}

resource "aws_dynamodb_table" "meals" {
  name = "${var.project_name}-meals"
  billing_mode = "PAY_PER_REQUEST"
  hash_key = "phone"
  range_key = "date"
  attribute { name = "phone"; type = "S" }
  attribute { name = "date"; type = "S" }
  ttl { attribute_name = "ttl"; enabled = true }
  point_in_time_recovery { enabled = true }
  tags = { Name = "${var.project_name}-meals" }
}

resource "aws_dynamodb_table" "feedback" {
  name = "${var.project_name}-feedback"
  billing_mode = "PAY_PER_REQUEST"
  hash_key = "phone"
  range_key = "timestamp"
  attribute { name = "phone"; type = "S" }
  attribute { name = "timestamp"; type = "S" }
  ttl { attribute_name = "ttl"; enabled = true }
  tags = { Name = "${var.project_name}-feedback" }
}

resource "aws_dynamodb_table" "token_usage" {
  name = "${var.project_name}-token-usage"
  billing_mode = "PAY_PER_REQUEST"
  hash_key = "phone"
  range_key = "timestamp"
  attribute { name = "phone"; type = "S" }
  attribute { name = "timestamp"; type = "S" }
  ttl { attribute_name = "ttl"; enabled = true }
  tags = { Name = "${var.project_name}-token-usage" }
}

resource "aws_dynamodb_table" "preferences" {
  name = "${var.project_name}-preferences"
  billing_mode = "PAY_PER_REQUEST"
  hash_key = "phone"
  attribute { name = "phone"; type = "S" }
  ttl { attribute_name = "ttl"; enabled = true }
  tags = { Name = "${var.project_name}-preferences" }
}
