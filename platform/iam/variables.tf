variable "account_id" {
  type = string
}

variable "partition" {
  type = string
}

variable "region" {
  type = string
}

variable "agent_model_arns" {
  description = "A map of all Bedrock foundation model ARNs keyed by agent name (e.g., agent1, agent2)."
  type        = map(string)
}
