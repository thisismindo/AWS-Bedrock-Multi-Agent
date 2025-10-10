output "agent1_agent_id" {
  value = aws_bedrockagent_agent.agent1_agent.agent_id
}

output "agent2_agent_id" {
  value = aws_bedrockagent_agent.agent2_agent.agent_id
}

output "agent1_alias_id" {
  value = aws_bedrockagent_agent_alias.agent1_alias.agent_alias_id
}

output "agent2_alias_id" {
  value = aws_bedrockagent_agent_alias.agent2_alias.agent_alias_id
}

output "agent1_agent_alias_arn" {
  value = "arn:${var.partition}:bedrock:${var.region}:${var.account_id}:agent-alias/${aws_bedrockagent_agent.agent1_agent.agent_id}/${aws_bedrockagent_agent_alias.agent1_alias.agent_alias_id}"
}

output "agent2_agent_alias_arn" {
  value = "arn:${var.partition}:bedrock:${var.region}:${var.account_id}:agent-alias/${aws_bedrockagent_agent.agent2_agent.agent_id}/${aws_bedrockagent_agent_alias.agent2_alias.agent_alias_id}"
}

output "debug_partition" {
  value = var.partition
}
