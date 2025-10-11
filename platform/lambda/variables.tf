variable "partition" {
  type = string
}

variable "region" {
  type = string
}

variable "account_id" {
  type = string
}

variable "agent_ids" {
  description = "Map of all Bedrock Agent IDs, keyed by agent name (e.g., agent1, agent2)."
  type        = map(string)
}

variable "agent_alias_arns" {
  description = "Map of all Bedrock Agent Alias ARNs, keyed by agent name."
  type        = map(string)
}
