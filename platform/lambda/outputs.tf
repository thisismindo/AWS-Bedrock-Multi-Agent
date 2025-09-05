output "lambda_function_arn" {
  value = aws_lambda_function.invoke_agent.arn
}

output "lambda_function_name" {
  value = aws_lambda_function.invoke_agent.function_name
}
