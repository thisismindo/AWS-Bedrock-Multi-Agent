resource "aws_iam_role" "bedrock_agent" {
  name = "AmazonBedrockExecutionRoleForMultiAgents"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "bedrock.amazonaws.com"
        }
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.account_id
          }
          ArnLike = {
            "aws:SourceArn" = "arn:${var.partition}:bedrock:${var.region}:${var.account_id}:agent/*"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "bedrock_agent_policy" {
  name = "AmazonBedrockAgentMultiModelPolicy"
  role = aws_iam_role.bedrock_agent.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "BedrockModelInvoke"
        Action = [
          "bedrock:InvokeModel",
          "bedrock:InvokeModelWithResponseStream"
        ]
        Effect   = "Allow"
        Resource = [
          for arn in values(var.agent_model_arns) : "arn:${var.partition}:bedrock:${var.region}::foundation-model/${arn}"
        ]
      },
      {
        Sid    = "BedrockGuardrail"
        Action = [
          "bedrock:ApplyGuardrail"
        ]
        Effect   = "Allow"
        Resource = var.guardrail_arn
      }
    ]
  })
}
