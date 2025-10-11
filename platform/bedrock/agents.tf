resource "aws_bedrockagent_agent" "agents" {
  for_each                  = local.agents
  agent_name                = each.value.name
  agent_resource_role_arn   = var.bedrock_role_arn
  description               = each.value.description
  foundation_model          = each.value.model_id_var
  instruction               = each.value.instruction
  prepare_agent             = false
}

resource "time_sleep" "wait_for_stabilization" {
  for_each        = local.agents
  create_duration = "180s"
  triggers = {
    agent_id = aws_bedrockagent_agent.agents[each.key].id
  }
}

resource "null_resource" "prepare_agent_and_wait" {
  for_each = aws_bedrockagent_agent.agents

  depends_on = [
    time_sleep.wait_for_stabilization
  ]

  provisioner "local-exec" {
    command = <<-EOT
      AGENT_ID="${each.value.agent_id}"
      REGION="${var.region}"

      echo "Waiting for agent $AGENT_ID to be ready for preparation..."

      while true; do
        STATUS=$(aws bedrock-agent get-agent --agent-id $AGENT_ID --region $REGION --query 'agent.agentStatus' --output text)

        if [ "$STATUS" = "CREATED" ] || [ "$STATUS" = "NOT_PREPARED" ] || [ "$STATUS" = "PREPARED" ]; then
          echo "Agent $AGENT_ID is in state $STATUS, proceeding with preparation command."
          break
        else
          echo "Agent $AGENT_ID status is currently $STATUS. Waiting 10 seconds..."
          sleep 10
        fi
      done

      aws bedrock-agent prepare-agent --agent-id $AGENT_ID --region $REGION
    EOT
    interpreter = ["bash", "-c"]
  }

  provisioner "local-exec" {
    command = <<-EOT
      AGENT_ID="${each.value.agent_id}"
      REGION="${var.region}"

      while true; do
        STATUS=$(aws bedrock-agent get-agent --agent-id $AGENT_ID --region $REGION --query 'agent.agentStatus' --output text)

        if [ "$STATUS" = "PREPARED" ]; then
          echo "Agent $AGENT_ID is now PREPARED. Continuing deployment."
          break
        elif [ "$STATUS" = "FAILED" ]; then
          echo "Agent $AGENT_ID failed preparation. Stopping deployment."
          exit 1
        else
          echo "Agent $AGENT_ID status is currently $STATUS. Waiting 10 seconds..."
          sleep 10
        fi
      done
    EOT
    interpreter = ["bash", "-c"]
  }
}

resource "aws_bedrockagent_agent_alias" "aliases" {
  for_each         = local.agents
  agent_alias_name = each.value.alias_name
  agent_id         = aws_bedrockagent_agent.agents[each.key].id

  depends_on       = [
    null_resource.prepare_agent_and_wait
  ]
}

