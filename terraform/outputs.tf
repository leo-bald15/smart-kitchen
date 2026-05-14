output "bedrock_kb_id" {
  value       = aws_bedrock_knowledge_base.cocina.id
  description = "Bedrock Knowledge Base ID"
}

output "api_endpoint" {
  value       = aws_apigatewayv2_api.cocina_api.api_endpoint
  description = "API Gateway endpoint"
}

output "webhook_url" {
  value       = "${aws_apigatewayv2_api.cocina_api.api_endpoint}/webhook"
  description = "WhatsApp webhook URL"
}

output "users_table" {
  value       = aws_dynamodb_table.users.name
  description = "DynamoDB users table"
}

output "chat_handler_function" {
  value       = aws_lambda_function.chat_handler.function_name
  description = "Chat handler Lambda function"
}

output "menu_generator_function" {
  value       = aws_lambda_function.menu_generator.function_name
  description = "Menu generator Lambda function"
}
