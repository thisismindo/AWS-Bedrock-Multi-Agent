data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "${path.module}/../../app/src"
  output_path = "${path.module}/../../app/lambda.zip"
}

resource "aws_iam_role" "lambda_role" {
  name = "BedrockAgentLambdaRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy" "lambda_policy" {
  name = "BedrockAgentInvokePolicy"
  role = aws_iam_role.lambda_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = "bedrock:InvokeAgent"
        Effect   = "Allow"
        Resource = [
          "arn:${var.partition}:bedrock:${var.region}:${var.account_id}:agent/${var.agent1_agent_id}",
          "arn:${var.partition}:bedrock:${var.region}:${var.account_id}:agent/${var.agent2_agent_id}",
          var.agent1_agent_alias_arn,
          var.agent2_agent_alias_arn
        ]
      },
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Effect   = "Allow"
        Resource = "arn:${var.partition}:logs:${var.region}:${var.account_id}:log-group:/aws/lambda/*"
      }
    ]
  })
}

resource "aws_lambda_function" "invoke_agent" {
  filename      = data.archive_file.lambda_zip.output_path
  function_name = "InvokeBedrockAgent"
  role          = aws_iam_role.lambda_role.arn
  handler       = "main.lambda_handler"
  runtime       = "python3.12"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
}
