resource "aws_s3_bucket" "recipes_kb" {
  bucket = "${var.project_name}-recipes-kb-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket_versioning" "recipes_kb" {
  bucket = aws_s3_bucket.recipes_kb.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "recipes_kb" {
  bucket = aws_s3_bucket.recipes_kb.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "recipes_kb" {
  bucket = aws_s3_bucket.recipes_kb.id
  block_public_acls = true
  block_public_policy = true
  ignore_public_acls = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "breakfast_recipes" {
  bucket = aws_s3_bucket.recipes_kb.id
  key = "recipes/breakfast.json"
  source = "${path.module}/../data/recipes/breakfast.json"
  etag = filemd5("${path.module}/../data/recipes/breakfast.json")
}

resource "aws_s3_object" "lunch_recipes" {
  bucket = aws_s3_bucket.recipes_kb.id
  key = "recipes/lunch.json"
  source = "${path.module}/../data/recipes/lunch.json"
  etag = filemd5("${path.module}/../data/recipes/lunch.json")
}

resource "aws_s3_object" "dinner_recipes" {
  bucket = aws_s3_bucket.recipes_kb.id
  key = "recipes/dinner.json"
  source = "${path.module}/../data/recipes/dinner.json"
  etag = filemd5("${path.module}/../data/recipes/dinner.json")
}

resource "aws_s3_object" "snacks_recipes" {
  bucket = aws_s3_bucket.recipes_kb.id
  key = "recipes/snacks.json"
  source = "${path.module}/../data/recipes/snacks.json"
  etag = filemd5("${path.module}/../data/recipes/snacks.json")
}

resource "aws_s3_object" "pricing_cdmx" {
  bucket = aws_s3_bucket.recipes_kb.id
  key = "pricing/cdmx_2024.json"
  source = "${path.module}/../data/pricing/cdmx_2024.json"
  etag = filemd5("${path.module}/../data/pricing/cdmx_2024.json")
}

resource "aws_s3_object" "pricing_monterrey" {
  bucket = aws_s3_bucket.recipes_kb.id
  key = "pricing/monterrey_2024.json"
  source = "${path.module}/../data/pricing/monterrey_2024.json"
  etag = filemd5("${path.module}/../data/pricing/monterrey_2024.json")
}

resource "aws_s3_object" "pricing_guadalajara" {
  bucket = aws_s3_bucket.recipes_kb.id
  key = "pricing/guadalajara_2024.json"
  source = "${path.module}/../data/pricing/guadalajara_2024.json"
  etag = filemd5("${path.module}/../data/pricing/guadalajara_2024.json")
}

resource "aws_s3_bucket" "lambda_deployments" {
  bucket = "${var.project_name}-lambda-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket_versioning" "lambda_deployments" {
  bucket = aws_s3_bucket.lambda_deployments.id
  versioning_configuration {
    status = "Enabled"
  }
}
