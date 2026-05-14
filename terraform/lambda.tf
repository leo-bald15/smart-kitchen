resource "aws_lambda_function" "chat_handler" {
  filename = "${path.module}/../lambdas/chat_handler.zip"
  function_name = "${var.project_name}-chat-handler"
  role = aws_iam_role.lambda_bedrock_role.arn
  handler = "handler.handler"
  runtime = "python3.12"
  timeout = 30
  memory_size = 512
  source_code_hash = filebase64sha256("${path.module}/../lambdas/chat_handler.zip")

  environment {
    variables = {
      BEDROCK_KB_ID = aws_bedrock_knowledge_base.cocina.id
      ANTHROPIC_API_KEY = var.anthropic_api_key
      WHATSAPP_TOKEN = var.whatsapp_token
      WHATSAPP_PHONE_ID = var.whatsapp_phone_number_id
      USERS_TABLE = aws_dynamodb_table.users.name
      MEALS_TABLE = aws_dynamodb_table.meals.name
      FEEDBACK_TABLE = aws_dynamodb_table.feedback.name
      PREFERENCES_TABLE = aws_dynamodb_table.preferences.name
      TOKEN_USAGE_TABLE = aws_dynamodb_table.token_usage.name
    }
  }

  depends_on = [aws_iam_role_policy.lambda_bedrock_policy, aws_dynamodb_table.users]
}

resource "aws_lambda_function" "menu_generator" {
  filename = "${path.module}/../lambdas/menu_generator.zip"
  function_name = "${var.project_name}-menu-generator"
  role = aws_iam_role.lambda_bedrock_role.arn
  handler = "handler.handler"
  runtime = "python3.12"
  timeout = 60
  memory_size = 1024
  source_code_hash = filebase64sha256("${path.module}/../lambdas/menu_generator.zip")

  environment {
    variables = {
      BEDROCK_KB_ID = aws_bedrock_knowledge_base.cocina.id
      ANTHROPIC_API_KEY = var.anthropic_api_key
      WHATSAPP_TOKEN = var.whatsapp_token
      WHATSAPP_PHONE_ID = var.whatsapp_phone_number_id
      USERS_TABLE = aws_dynamodb_table.users.name
      MEALS_TABLE = aws_dynamodb_table.meals.name
      PREFERENCES_TABLE = aws_dynamodb_table.preferences.name
      TOKEN_USAGE_TABLE = aws_dynamodb_table.token_usage.name
    }
  }

  depends_on = [aws_iam_role_policy.lambda_bedrock_policy, aws_dynamodb_table.users]
}
