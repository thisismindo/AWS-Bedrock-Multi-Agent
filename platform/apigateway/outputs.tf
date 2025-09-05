output "api_endpoint" {
  value = "https://${aws_api_gateway_rest_api.agent_api.id}.execute-api.${var.region}.amazonaws.com/${aws_api_gateway_stage.agent_stage.stage_name}/invoke"
}
