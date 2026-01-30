data "aws_bedrock_foundation_model" "agent1_proxy" {
  model_id = "meta.llama3-8b-instruct-v1:0"
}

data "aws_bedrock_foundation_model" "agent2_proxy" {
  model_id = "meta.llama3-8b-instruct-v1:0"
}
