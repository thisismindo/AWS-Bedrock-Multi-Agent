output "agent_ids" {
  description = "A map of Bedrock Agent IDs keyed by agent name."
  value = {
    for k, v in aws_bedrockagent_agent.agents : k => v.agent_id
  }
}

output "agent_alias_arns" {
  description = "A map of Bedrock Agent Alias ARNs keyed by agent name."
  value = {
    for k, v in aws_bedrockagent_agent_alias.aliases : k => v.agent_alias_arn
  }
}

output "agent_alias_ids" {
  description = "A map of Bedrock Agent Alias IDs keyed by agent name."
  value = {
    for k, v in aws_bedrockagent_agent_alias.aliases : k => v.agent_alias_id
  }
}

output "custom_agent_guardrail_arn" {
  value       = aws_bedrock_guardrail.custom_agent_guardrail.guardrail_arn
  description = "The ARN of the custom Bedrock Guardrail."
}

output "debug_partition" {
  value = var.partition
}
