module "bedrock_agents" {
  source                    = "./bedrock"
  bedrock_role_arn          = module.iam.bedrock_role_arn
  openai_model_id           = data.aws_bedrock_foundation_model.openai_proxy.model_id
  gemini_model_id           = data.aws_bedrock_foundation_model.gemini_proxy.model_id
  region                    = local.region
  account_id                = local.account_id
  partition                 = local.partition
}

module "lambda" {
  source                  = "./lambda"
  partition               = local.partition
  region                  = local.region
  account_id              = local.account_id
  openai_agent_alias_arn  = module.bedrock_agents.openai_agent_alias_arn
  gemini_agent_alias_arn  = module.bedrock_agents.gemini_agent_alias_arn
  openai_agent_id         = module.bedrock_agents.openai_agent_id
  gemini_agent_id         = module.bedrock_agents.gemini_agent_id
}

module "iam" {
  source           = "./iam"
  account_id       = local.account_id
  partition        = local.partition
  region           = local.region
  openai_model_arn = data.aws_bedrock_foundation_model.openai_proxy.model_id
  gemini_model_arn = data.aws_bedrock_foundation_model.gemini_proxy.model_id
}

module "apigateway" {
  source           = "./apigateway"
  lambda_arn       = module.lambda.lambda_function_arn
  lambda_name      = module.lambda.lambda_function_name
  region           = local.region
  account_id       = local.account_id
}
