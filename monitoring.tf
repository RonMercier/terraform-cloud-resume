# ---------- Notifications ----------
resource "aws_sns_topic" "alerts" {
  name = "portfolio-alerts"
}

resource "aws_sns_topic_subscription" "alerts_email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# Alarms can only notify a topic in their own region, so CloudFront
# (us-east-1) needs its own topic.
resource "aws_sns_topic" "alerts_use1" {
  provider = aws.use1
  name     = "portfolio-alerts-use1"
}

resource "aws_sns_topic_subscription" "alerts_use1_email" {
  provider  = aws.use1
  topic_arn = aws_sns_topic.alerts_use1.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# ---------- Logs ----------
# Already exists (Lambda created it). Imported, then retention set.
resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/visitor-counter-lambda"
  retention_in_days = 30
}

# ---------- Alarms ----------
resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "portfolio-lambda-errors"
  alarm_description   = "visitor-counter-lambda reported at least one error in 5 minutes"
  namespace           = "AWS/Lambda"
  metric_name         = "Errors"
  dimensions          = { FunctionName = aws_lambda_function.visitor_counter.function_name }
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "lambda_throttles" {
  alarm_name          = "portfolio-lambda-throttles"
  alarm_description   = "visitor-counter-lambda was throttled (reserved concurrency is 5)"
  namespace           = "AWS/Lambda"
  metric_name         = "Throttles"
  dimensions          = { FunctionName = aws_lambda_function.visitor_counter.function_name }
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "api_5xx" {
  alarm_name        = "portfolio-api-5xx"
  alarm_description = "The visitor counter API returned at least one 5xx in 5 minutes"
  namespace         = "AWS/ApiGateway"
  metric_name       = "5xx"
  dimensions = {
    ApiId = aws_apigatewayv2_api.http_api.id
    Stage = aws_apigatewayv2_stage.default.name
  }
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "cloudfront_5xx" {
  provider          = aws.use1
  alarm_name        = "portfolio-cloudfront-5xx-rate"
  alarm_description = "CloudFront 5xx error rate above 5 percent for two 5-minute periods"
  namespace         = "AWS/CloudFront"
  metric_name       = "5xxErrorRate"
  dimensions = {
    DistributionId = aws_cloudfront_distribution.site.id
    Region         = "Global"
  }
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 5
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts_use1.arn]
  ok_actions          = [aws_sns_topic.alerts_use1.arn]
}

# API Gateway access logs (one JSON line per request)
resource "aws_cloudwatch_log_group" "api_access" {
  name              = "/aws/vendedlogs/apigateway/portfolio-access"
  retention_in_days = 30
}

# Alarm if any invocation takes over 2s (healthy max is a few hundred ms, timeout is 10s)
resource "aws_cloudwatch_metric_alarm" "lambda_duration" {
  alarm_name          = "portfolio-lambda-duration"
  alarm_description   = "A visitor-counter invocation took longer than 2 seconds"
  namespace           = "AWS/Lambda"
  metric_name         = "Duration"
  dimensions          = { FunctionName = aws_lambda_function.visitor_counter.function_name }
  statistic           = "Maximum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 2000
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}
