provider "aws" {
  region = "us-east-1"
}

# 1. Variáveis (Para não deixar senhas no código)
variable "telegram_token" {}
variable "telegram_chat_id" {}

# 2. Compactar o código Python automaticamente
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "lambda_function.py"
  output_path = "lambda_function.zip"
}

# 3. Criar a Role (Crachá) da Lambda
resource "aws_iam_role" "lambda_role" {
  name = "budget_guardian_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

# 4. Dar permissão para ler Custos (Cost Explorer) e Logs
resource "aws_iam_policy" "lambda_policy" {
  name = "budget_guardian_policy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ce:GetCostAndUsage",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_policy" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# 5. Criar a Função Lambda
resource "aws_lambda_function" "budget_guardian" {
  filename         = "lambda_function.zip"
  function_name    = "AWS-Budget-Guardian"
  role             = aws_iam_role.lambda_role.arn
  handler          = "lambda_function.lambda_handler"
  runtime          = "python3.9"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  timeout          = 10

  environment {
    variables = {
      TELEGRAM_TOKEN   = var.telegram_token
      TELEGRAM_CHAT_ID = var.telegram_chat_id
      LIMIT_AMOUNT     = "5.0"
    }
  }
}

# 6. Criar o Agendamento (EventBridge) - Roda todo dia as 12:00 UTC (09:00 BRT)
resource "aws_cloudwatch_event_rule" "daily_trigger" {
  name                = "daily_budget_check"
  description         = "Dispara o Budget Guardian todo dia"
  schedule_expression = "cron(0 12 * * ? *)"
}

resource "aws_cloudwatch_event_target" "target_lambda" {
  rule      = aws_cloudwatch_event_rule.daily_trigger.name
  target_id = "SendToLambda"
  arn       = aws_lambda_function.budget_guardian.arn
}

# 7. Permissão para o EventBridge invocar a Lambda
resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.budget_guardian.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.daily_trigger.arn
}