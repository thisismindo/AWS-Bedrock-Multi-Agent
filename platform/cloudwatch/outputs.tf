output "lambda_errors_alarm_arn" {
  description = "ARN of the Lambda errors alarm."
  value       = aws_cloudwatch_metric_alarm.lambda_errors.arn
}

output "lambda_throttles_alarm_arn" {
  description = "ARN of the Lambda throttles alarm."
  value       = aws_cloudwatch_metric_alarm.lambda_throttles.arn
}

output "api_gateway_5xx_alarm_arn" {
  description = "ARN of the API Gateway 5XX errors alarm."
  value       = aws_cloudwatch_metric_alarm.api_gateway_5xx.arn
}

output "api_gateway_4xx_alarm_arn" {
  description = "ARN of the API Gateway 4XX errors alarm."
  value       = aws_cloudwatch_metric_alarm.api_gateway_4xx.arn
}
