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
        Action   = "bedrock:InvokeModel"
        Effect   = "Allow"
        Resource = [
          "arn:${var.partition}:bedrock:${var.region}::foundation-model/${var.agent1_model_arn}",
          "arn:${var.partition}:bedrock:${var.region}::foundation-model/${var.agent2_model_arn}"
        ]
      }
    ]
  })
}
