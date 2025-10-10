output "agent1_agent_id" {
  value = module.bedrock_agents.agent1_agent_id
}

output "agent2_agent_id" {
  value = module.bedrock_agents.agent2_agent_id
}

output "agent1_alias_id" {
  value = module.bedrock_agents.agent1_alias_id
}

output "agent2_alias_id" {
  value = module.bedrock_agents.agent2_alias_id
}

output "agent1_agent_alias_arn" {
  value = module.bedrock_agents.agent1_agent_alias_arn
}

output "agent2_agent_alias_arn" {
  value = module.bedrock_agents.agent2_agent_alias_arn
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
