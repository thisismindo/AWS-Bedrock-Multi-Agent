data "aws_bedrock_foundation_model" "agent1_proxy" {
  model_id = "arn:aws:bedrock:${local.region}::foundation-model/openai.gpt-oss-120b-1:0"
}

data "aws_bedrock_foundation_model" "agent2_proxy" {
  model_id = "arn:aws:bedrock:${local.region}::foundation-model/amazon.titan-text-express-v1"
}
