module "bedrock_agents" {
  source                    = "./bedrock"
  bedrock_role_arn          = module.iam.bedrock_role_arn
  region                    = local.region
  account_id                = local.account_id
  partition                 = local.partition

  agent_model_configs = {
    agent1 = {
      model_id    = data.aws_bedrock_foundation_model.agent1_proxy.model_id
      instruction = "Act as an Agent1-compatible assistant, providing concise and accurate responses."
      description = "Agent mimicking Agent1 behavior"
      alias_name  = "Agent1ProxyAlias"
    }
    agent2 = {
      model_id    = data.aws_bedrock_foundation_model.agent2_proxy.model_id
      instruction = "Act as a Agent2-compatible assistant, focusing on creative and contextual responses."
      description = "Agent mimicking Agent2 behavior"
      alias_name  = "Agent2ProxyAlias"
    }
  }
}

module "lambda" {
  source                  = "./lambda"
  partition               = local.partition
  region                  = local.region
  account_id              = local.account_id
  agent_ids               = module.bedrock_agents.agent_ids
  agent_alias_arns        = module.bedrock_agents.agent_alias_arns
}

module "iam" {
  source           = "./iam"
  account_id       = local.account_id
  partition        = local.partition
  region           = local.region
  guardrail_arn    = module.bedrock_agents.custom_agent_guardrail_arn

  agent_model_arns = {
    agent1 = data.aws_bedrock_foundation_model.agent1_proxy.model_id
    agent2 = data.aws_bedrock_foundation_model.agent2_proxy.model_id
  }
}

module "apigateway" {
  source           = "./apigateway"
  lambda_arn       = module.lambda.lambda_function_arn
  lambda_name      = module.lambda.lambda_function_name
  region           = local.region
  account_id       = local.account_id
}

module "cloudwatch" {
  source               = "./cloudwatch"
  lambda_function_name = module.lambda.lambda_function_name
  api_gateway_name     = module.apigateway.rest_api_name
  api_gateway_stage    = module.apigateway.stage_name
}
