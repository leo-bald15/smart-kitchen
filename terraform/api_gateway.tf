resource "aws_apigatewayv2_api" "cocina_api" {
  name = "${var.project_name}-api"
  protocol_type = "HTTP"
  cors_configuration {
    allow_origins = ["*"]
    allow_methods = ["POST", "OPTIONS"]
    allow_headers = ["*"]
  }
  tags = { Name = "${var.project_name}-api" }
}

resource "aws_apigatewayv2_integration" "chat_integration" {
  api_id = aws_apigatewayv2_api.cocina_api.id
  integration_type = "AWS_PROXY"
  integration_method = "POST"
  integration_uri = aws_lambda_function.chat_handler.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "webhook" {
  api_id = aws_apigatewayv2_api.cocina_api.id
  route_key = "POST /webhook"
  target = "integrations/${aws_apigatewayv2_integration.chat_integration.id}"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id = aws_apigatewayv2_api.cocina_api.id
  name = "$default"
  auto_deploy = true
}

resource "aws_lambda_permission" "api_gateway" {
  statement_id = "AllowAPIGatewayInvoke"
  action = "lambda:InvokeFunction"
  function_name = aws_lambda_function.chat_handler.function_name
  principal = "apigateway.amazonaws.com"
  source_arn = "${aws_apigatewayv2_api.cocina_api.execution_arn}/*/*"
}
