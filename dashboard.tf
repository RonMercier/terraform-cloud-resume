resource "aws_cloudwatch_dashboard" "portfolio" {
  dashboard_name = "portfolio-overview"

  dashboard_body = jsonencode({
    widgets = [
      {
        type = "metric", x = 0, y = 0, width = 12, height = 6
        properties = {
          title  = "Lambda: invocations, errors, throttles"
          region = "us-east-2"
          view   = "timeSeries"
          period = 300
          stat   = "Sum"
          metrics = [
            ["AWS/Lambda", "Invocations", "FunctionName", aws_lambda_function.visitor_counter.function_name],
            ["AWS/Lambda", "Errors", "FunctionName", aws_lambda_function.visitor_counter.function_name],
            ["AWS/Lambda", "Throttles", "FunctionName", aws_lambda_function.visitor_counter.function_name]
          ]
        }
      },
      {
        type = "metric", x = 12, y = 0, width = 12, height = 6
        properties = {
          title  = "Lambda: duration (ms)"
          region = "us-east-2"
          view   = "timeSeries"
          period = 300
          metrics = [
            ["AWS/Lambda", "Duration", "FunctionName", aws_lambda_function.visitor_counter.function_name, { stat = "Average", label = "avg" }],
            ["AWS/Lambda", "Duration", "FunctionName", aws_lambda_function.visitor_counter.function_name, { stat = "p95", label = "p95" }],
            ["AWS/Lambda", "Duration", "FunctionName", aws_lambda_function.visitor_counter.function_name, { stat = "Maximum", label = "max" }]
          ]
        }
      },
      {
        type = "metric", x = 0, y = 6, width = 12, height = 6
        properties = {
          title  = "API Gateway: requests and errors"
          region = "us-east-2"
          view   = "timeSeries"
          period = 300
          stat   = "Sum"
          metrics = [
            ["AWS/ApiGateway", "Count", "ApiId", aws_apigatewayv2_api.http_api.id, "Stage", aws_apigatewayv2_stage.default.name],
            ["AWS/ApiGateway", "4xx", "ApiId", aws_apigatewayv2_api.http_api.id, "Stage", aws_apigatewayv2_stage.default.name],
            ["AWS/ApiGateway", "5xx", "ApiId", aws_apigatewayv2_api.http_api.id, "Stage", aws_apigatewayv2_stage.default.name]
          ]
        }
      },
      {
        type = "metric", x = 12, y = 6, width = 12, height = 6
        properties = {
          title  = "API Gateway: latency (ms)"
          region = "us-east-2"
          view   = "timeSeries"
          period = 300
          metrics = [
            ["AWS/ApiGateway", "Latency", "ApiId", aws_apigatewayv2_api.http_api.id, "Stage", aws_apigatewayv2_stage.default.name, { stat = "p95", label = "latency p95" }],
            ["AWS/ApiGateway", "IntegrationLatency", "ApiId", aws_apigatewayv2_api.http_api.id, "Stage", aws_apigatewayv2_stage.default.name, { stat = "p95", label = "integration p95" }]
          ]
        }
      },
      {
        type = "metric", x = 0, y = 12, width = 12, height = 6
        properties = {
          title  = "DynamoDB: writes and throttles"
          region = "us-east-2"
          view   = "timeSeries"
          period = 300
          stat   = "Sum"
          metrics = [
            ["AWS/DynamoDB", "ConsumedWriteCapacityUnits", "TableName", aws_dynamodb_table.visitor_count.name],
            ["AWS/DynamoDB", "WriteThrottleEvents", "TableName", aws_dynamodb_table.visitor_count.name]
          ]
        }
      },
      {
        type = "metric", x = 12, y = 12, width = 12, height = 6
        properties = {
          title  = "CloudFront: requests (us-east-1)"
          region = "us-east-1"
          view   = "timeSeries"
          period = 300
          stat   = "Sum"
          metrics = [
            ["AWS/CloudFront", "Requests", "DistributionId", aws_cloudfront_distribution.site.id, "Region", "Global"]
          ]
        }
      },
      {
        type = "metric", x = 0, y = 18, width = 12, height = 6
        properties = {
          title  = "CloudFront: error rates % (us-east-1)"
          region = "us-east-1"
          view   = "timeSeries"
          period = 300
          stat   = "Average"
          metrics = [
            ["AWS/CloudFront", "4xxErrorRate", "DistributionId", aws_cloudfront_distribution.site.id, "Region", "Global"],
            ["AWS/CloudFront", "5xxErrorRate", "DistributionId", aws_cloudfront_distribution.site.id, "Region", "Global"]
          ]
        }
      },
      {
        type = "alarm", x = 12, y = 18, width = 12, height = 6
        properties = {
          title = "Alarm status (us-east-2)"
          alarms = [
            aws_cloudwatch_metric_alarm.lambda_errors.arn,
            aws_cloudwatch_metric_alarm.lambda_throttles.arn,
            aws_cloudwatch_metric_alarm.api_5xx.arn
          ]
        }
      },
      {
        type = "log", x = 0, y = 24, width = 24, height = 6
        properties = {
          title  = "Recent Lambda errors (JSON logs)"
          region = "us-east-2"
          view   = "table"
          query  = "SOURCE '/aws/lambda/visitor-counter-lambda' | fields @timestamp, level, message, outcome | filter level = \"ERROR\" | sort @timestamp desc | limit 20"
        }
      }
    ]
  })
}
