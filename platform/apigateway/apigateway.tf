resource "aws_api_gateway_rest_api" "agent_api" {
  name        = "BedrockAgentAPI"
  description = "API Gateway for invoking Bedrock Agent Lambda"
}

resource "aws_api_gateway_resource" "agent_resource" {
  rest_api_id = aws_api_gateway_rest_api.agent_api.id
  parent_id   = aws_api_gateway_rest_api.agent_api.root_resource_id
  path_part   = "invoke"
}

resource "aws_api_gateway_method" "post_method" {
  rest_api_id   = aws_api_gateway_rest_api.agent_api.id
  resource_id   = aws_api_gateway_resource.agent_resource.id
  http_method   = "POST"
  authorization = "NONE"
  api_key_required = true
}

resource "aws_api_gateway_integration" "lambda_integration" {
  rest_api_id             = aws_api_gateway_rest_api.agent_api.id
  resource_id             = aws_api_gateway_resource.agent_resource.id
  http_method             = aws_api_gateway_method.post_method.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = "arn:aws:apigateway:${var.region}:lambda:path/2015-03-31/functions/${var.lambda_arn}/invocations"
}

resource "aws_api_gateway_deployment" "agent_deployment" {
  rest_api_id = aws_api_gateway_rest_api.agent_api.id
  depends_on  = [aws_api_gateway_integration.lambda_integration]
}

resource "aws_api_gateway_stage" "agent_stage" {
  rest_api_id   = aws_api_gateway_rest_api.agent_api.id
  deployment_id = aws_api_gateway_deployment.agent_deployment.id
  stage_name    = "dev"
}

resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = var.lambda_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "arn:aws:execute-api:${var.region}:${var.account_id}:${aws_api_gateway_rest_api.agent_api.id}/*/${aws_api_gateway_method.post_method.http_method}/invoke"
}

resource "aws_api_gateway_api_key" "agent_api_key" {
  name        = "BedrockAgentAPIKey"
  description = "API Key for Bedrock Agent API"
  enabled     = true
}

resource "aws_api_gateway_usage_plan" "agent_usage_plan" {
  name        = "BedrockAgentUsagePlan"
  description = "Usage plan for Bedrock Agent API"

  api_stages {
    api_id = aws_api_gateway_rest_api.agent_api.id
    stage  = aws_api_gateway_stage.agent_stage.stage_name
  }

  throttle_settings {
    burst_limit = 5000
    rate_limit  = 10000
  }
}

resource "aws_api_gateway_usage_plan_key" "agent_usage_plan_key" {
  key_id        = aws_api_gateway_api_key.agent_api_key.id
  key_type      = "API_KEY"
  usage_plan_id = aws_api_gateway_usage_plan.agent_usage_plan.id
}
