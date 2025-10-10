module "bedrock_agents" {
  source                    = "./bedrock"
  bedrock_role_arn          = module.iam.bedrock_role_arn
  agent1_model_id           = data.aws_bedrock_foundation_model.agent1_proxy.model_id
  agent2_model_id           = data.aws_bedrock_foundation_model.agent2_proxy.model_id
  region                    = local.region
  account_id                = local.account_id
  partition                 = local.partition
}

module "lambda" {
  source                  = "./lambda"
  partition               = local.partition
  region                  = local.region
  account_id              = local.account_id
  agent1_agent_alias_arn  = module.bedrock_agents.agent1_agent_alias_arn
  agent2_agent_alias_arn  = module.bedrock_agents.agent2_agent_alias_arn
  agent1_agent_id         = module.bedrock_agents.agent1_agent_id
  agent2_agent_id         = module.bedrock_agents.agent2_agent_id
}

module "iam" {
  source           = "./iam"
  account_id       = local.account_id
  partition        = local.partition
  region           = local.region
  agent1_model_arn = data.aws_bedrock_foundation_model.agent1_proxy.model_id
  agent2_model_arn = data.aws_bedrock_foundation_model.agent2_proxy.model_id
}

module "apigateway" {
  source           = "./apigateway"
  lambda_arn       = module.lambda.lambda_function_arn
  lambda_name      = module.lambda.lambda_function_name
  region           = local.region
  account_id       = local.account_id
}
