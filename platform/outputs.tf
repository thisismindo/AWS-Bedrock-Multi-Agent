output "agent1_agent_id" {
  value = module.bedrock_agents.agent_ids["agent1"]
}

output "agent2_agent_id" {
  value = module.bedrock_agents.agent_ids["agent2"]
}

output "agent1_alias_id" {
  value = module.bedrock_agents.agent_alias_ids["agent1"]
}

output "agent2_alias_id" {
  value = module.bedrock_agents.agent_alias_ids["agent2"]
}

output "agent1_agent_alias_arn" {
  value = module.bedrock_agents.agent_alias_arns["agent1"]
}

output "agent2_agent_alias_arn" {
  value = module.bedrock_agents.agent_alias_arns["agent2"]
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
