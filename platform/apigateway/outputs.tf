output "api_endpoint" {
  value = "https://${aws_api_gateway_rest_api.agent_api.id}.execute-api.${var.region}.amazonaws.com/${aws_api_gateway_stage.agent_stage.stage_name}/invoke"
}

output "api_key" {
  value     = aws_api_gateway_api_key.agent_api_key.value
  sensitive = true
}

output "rest_api_name" {
  value = aws_api_gateway_rest_api.agent_api.name
}

output "stage_name" {
  value = aws_api_gateway_stage.agent_stage.stage_name
}
