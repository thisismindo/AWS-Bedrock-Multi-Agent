output "openai_agent_id" {
  value = aws_bedrockagent_agent.openai_agent.agent_id
}

output "gemini_agent_id" {
  value = aws_bedrockagent_agent.gemini_agent.agent_id
}

output "openai_alias_id" {
  value = aws_bedrockagent_agent_alias.openai_alias.agent_alias_id
}

output "gemini_alias_id" {
  value = aws_bedrockagent_agent_alias.gemini_alias.agent_alias_id
}

output "openai_agent_alias_arn" {
  value = "arn:${var.partition}:bedrock:${var.region}:${var.account_id}:agent-alias/${aws_bedrockagent_agent.openai_agent.agent_id}/${aws_bedrockagent_agent_alias.openai_alias.agent_alias_id}"
}

output "gemini_agent_alias_arn" {
  value = "arn:${var.partition}:bedrock:${var.region}:${var.account_id}:agent-alias/${aws_bedrockagent_agent.gemini_agent.agent_id}/${aws_bedrockagent_agent_alias.gemini_alias.agent_alias_id}"
}

output "debug_partition" {
  value = var.partition
}
