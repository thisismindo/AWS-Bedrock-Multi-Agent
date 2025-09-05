resource "aws_bedrockagent_agent" "openai_agent" {
  agent_name              = "OpenAIProxyAgent"
  agent_resource_role_arn = var.bedrock_role_arn
  description             = "Agent mimicking OpenAI behavior"
  foundation_model        = var.openai_model_id
  instruction             = "Act as an OpenAI-compatible assistant, providing concise and accurate responses."
}

resource "aws_bedrockagent_agent" "gemini_agent" {
  agent_name              = "GeminiProxyAgent"
  agent_resource_role_arn = var.bedrock_role_arn
  description             = "Agent mimicking Gemini behavior"
  foundation_model        = var.gemini_model_id
  instruction             = "Act as a Gemini-compatible assistant, focusing on creative and contextual responses."
}

resource "aws_bedrockagent_agent_alias" "openai_alias" {
  agent_alias_name = "OpenAIProxyAlias"
  agent_id         = aws_bedrockagent_agent.openai_agent.agent_id
}

resource "aws_bedrockagent_agent_alias" "gemini_alias" {
  agent_alias_name = "GeminiProxyAlias"
  agent_id         = aws_bedrockagent_agent.gemini_agent.agent_id
}

resource "terraform_data" "prepare_openai_agent" {
  triggers_replace = {
    agent_state = sha256(jsonencode(aws_bedrockagent_agent.openai_agent))
  }

  provisioner "local-exec" {
    command = "aws bedrock-agent prepare-agent --agent-id ${aws_bedrockagent_agent.openai_agent.agent_id} --region ${var.region}"
  }

  depends_on = [aws_bedrockagent_agent.openai_agent]
}

resource "terraform_data" "prepare_gemini_agent" {
  triggers_replace = {
    agent_state = sha256(jsonencode(aws_bedrockagent_agent.gemini_agent))
  }

  provisioner "local-exec" {
    command = "aws bedrock-agent prepare-agent --agent-id ${aws_bedrockagent_agent.gemini_agent.agent_id} --region ${var.region}"
  }

  depends_on = [aws_bedrockagent_agent.gemini_agent]
}
