variable "agent_model_configs" {
  description = "Configuration details for all Bedrock agents to be created."
  type = map(object({
    model_id    = string
    instruction = string
    description = string
    alias_name  = string
  }))
}

variable "bedrock_role_arn" {
  type = string
}

variable "region" {
  type = string
}

variable "account_id" {
  type = string
}

variable "partition" {
  type = string
}
