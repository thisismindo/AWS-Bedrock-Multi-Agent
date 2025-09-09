output "openai_agent_id" {
  value = module.bedrock_agents.openai_agent_id
}

output "gemini_agent_id" {
  value = module.bedrock_agents.gemini_agent_id
}

output "openai_alias_id" {
  value = module.bedrock_agents.openai_alias_id
}

output "gemini_alias_id" {
  value = module.bedrock_agents.gemini_alias_id
}

output "openai_agent_alias_arn" {
  value = module.bedrock_agents.openai_agent_alias_arn
}

output "gemini_agent_alias_arn" {
  value = module.bedrock_agents.gemini_agent_alias_arn
}

output "debug_partition" {
  value = local.partition
}

output "lambda_function_arn" {
  value = module.lambda.lambda_function_arn
}

output "api_gateway_endpoint" {
  value = module.apigateway.api_endpoint
}

output "api_gateway_api_key" {
  value = module.apigateway.api_key
  sensitive = true
}
