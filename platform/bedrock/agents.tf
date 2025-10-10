resource "aws_bedrockagent_agent" "agent1_agent" {
  agent_name              = "Agent1ProxyAgent"
  agent_resource_role_arn = var.bedrock_role_arn
  description             = "Agent mimicking Agent1 behavior"
  foundation_model        = var.agent1_model_id
  instruction             = "Act as an Agent1-compatible assistant, providing concise and accurate responses."
  prepare_agent           = false
}

resource "aws_bedrockagent_agent" "agent2_agent" {
  agent_name              = "Agent2ProxyAgent"
  agent_resource_role_arn = var.bedrock_role_arn
  description             = "Agent mimicking Agent2 behavior"
  foundation_model        = var.agent2_model_id
  instruction             = "Act as a Agent2-compatible assistant, focusing on creative and contextual responses."
  prepare_agent           = false
}

resource "time_sleep" "wait_for_agent1_stabilization" {
  create_duration = "90s"
  triggers = {
    agent_id = aws_bedrockagent_agent.agent1_agent.id
  }
}

resource "time_sleep" "wait_for_agent2_stabilization" {
  create_duration = "90s"
  triggers = {
    agent_id = aws_bedrockagent_agent.agent2_agent.id
  }
}


resource "aws_bedrockagent_agent_alias" "agent1_alias" {
  agent_alias_name = "Agent1ProxyAlias"
  agent_id         = aws_bedrockagent_agent.agent1_agent.id
  depends_on = [
    time_sleep.wait_for_agent1_stabilization
  ]
}

resource "aws_bedrockagent_agent_alias" "agent2_alias" {
  agent_alias_name = "Agent2ProxyAlias"
  agent_id         = aws_bedrockagent_agent.agent2_agent.id
  depends_on = [
    time_sleep.wait_for_agent2_stabilization
  ]
}

resource "terraform_data" "prepare_agent1_agent" {
  triggers_replace = {
    agent_state = sha256(jsonencode(aws_bedrockagent_agent.agent1_agent))
  }

  provisioner "local-exec" {
    command = "aws bedrock-agent prepare-agent --agent-id ${aws_bedrockagent_agent.agent1_agent.agent_id} --region ${var.region}"
  }

  depends_on = [aws_bedrockagent_agent.agent1_agent]
}

resource "terraform_data" "prepare_agent2_agent" {
  triggers_replace = {
    agent_state = sha256(jsonencode(aws_bedrockagent_agent.agent2_agent))
  }

  provisioner "local-exec" {
    command = "aws bedrock-agent prepare-agent --agent-id ${aws_bedrockagent_agent.agent2_agent.agent_id} --region ${var.region}"
  }

  depends_on = [aws_bedrockagent_agent.agent2_agent]
}
