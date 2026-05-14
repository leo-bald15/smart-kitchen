resource "aws_cloudwatch_event_rule" "morning_menu" {
  name = "${var.project_name}-morning-menu"
  description = "Trigger menu generation daily at 7am UTC"
  schedule_expression = "cron(0 7 * * ? *)"
}

resource "aws_cloudwatch_event_target" "menu_lambda" {
  rule = aws_cloudwatch_event_rule.morning_menu.name
  target_id = "CocinaMenuGenerator"
  arn = aws_lambda_function.menu_generator.arn
  input = jsonencode({ source = "eventbridge", action = "generate_morning_menu" })
}

resource "aws_lambda_permission" "allow_eventbridge_menu" {
  statement_id = "AllowExecutionFromEventBridge"
  action = "lambda:InvokeFunction"
  function_name = aws_lambda_function.menu_generator.function_name
  principal = "events.amazonaws.com"
  source_arn = aws_cloudwatch_event_rule.morning_menu.arn
}

resource "aws_cloudwatch_event_rule" "weekly_summary" {
  name = "${var.project_name}-weekly-summary"
  description = "Send weekly summary on Sundays at 10am UTC"
  schedule_expression = "cron(0 10 ? * SUN *)"
}

resource "aws_cloudwatch_event_target" "summary_lambda" {
  rule = aws_cloudwatch_event_rule.weekly_summary.name
  target_id = "CocinaWeeklySummary"
  arn = aws_lambda_function.menu_generator.arn
  input = jsonencode({ source = "eventbridge", action = "send_weekly_summary" })
}

resource "aws_lambda_permission" "allow_eventbridge_summary" {
  statement_id = "AllowExecutionFromEventBridgeSummary"
  action = "lambda:InvokeFunction"
  function_name = aws_lambda_function.menu_generator.function_name
  principal = "events.amazonaws.com"
  source_arn = aws_cloudwatch_event_rule.weekly_summary.arn
}
