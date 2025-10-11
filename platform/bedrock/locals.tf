locals {
  agents = {
    for k, v in var.agent_model_configs : k => {
      name             = "${k}ProxyAgent"
      description      = v.description
      model_id_var     = v.model_id
      instruction      = v.instruction
      alias_name       = v.alias_name
    }
  }
}
