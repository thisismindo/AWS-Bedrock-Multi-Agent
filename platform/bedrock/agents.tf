resource "aws_bedrockagent_agent" "agents" {
  for_each                  = local.agents
  agent_name                = each.value.name
  agent_resource_role_arn   = var.bedrock_role_arn
  description               = each.value.description
  foundation_model          = each.value.model_id_var
  instruction               = each.value.instruction
  prepare_agent             = false

  memory_configuration {
    enabled_memory_types = ["SESSION_SUMMARY"]
    storage_days         = 7
  }

  guardrail_configuration {
    guardrail_identifier = aws_bedrock_guardrail.custom_agent_guardrail.guardrail_arn
    guardrail_version    = aws_bedrock_guardrail_version.published_version.version
  }
}

resource "aws_bedrock_guardrail" "custom_agent_guardrail" {
  name                      = "AgentCustomGuardrail"
  blocked_input_messaging   = "I cannot process your request because it violates our safety policy. Please rephrase your query."
  blocked_outputs_messaging = "The model's response was blocked due to a safety violation."

  content_policy_config {
    filters_config {
      type            = "HATE"
      input_strength  = "HIGH"
      output_strength = "HIGH"
    }
  }

  word_policy_config {
    words_config {
      text = "financial-advice"
    }
    words_config {
      text = "proprietary-info"
    }
    managed_word_lists_config {
      type = "PROFANITY"
    }
  }

  sensitive_information_policy_config {
    pii_entities_config {
      action = "BLOCK"
      type   = "ADDRESS"
    }
    pii_entities_config {
      action = "BLOCK"
      type   = "EMAIL"
    }
    pii_entities_config {
      action = "BLOCK"
      type   = "PHONE"
    }
    regexes_config {
      action      = "BLOCK"
      name        = "CreditCardBlocker"
      pattern     = "(4|5[1-5]|6011|3[47])[ -]?\\d{4}[ -]?\\d{4}[ -]?\\d{4}"
    }
  }
}

resource "aws_bedrock_guardrail_version" "published_version" {
  guardrail_arn = aws_bedrock_guardrail.custom_agent_guardrail.guardrail_arn
  description   = "Bedrock Agent Guardrail version"
  skip_destroy  = true
}

resource "time_sleep" "wait_for_stabilization" {
  for_each        = local.agents
  create_duration = "120s"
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

