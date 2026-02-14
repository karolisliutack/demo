data "archive_file" "lambda" {
  type        = "zip"
  source_dir  = var.source_dir
  output_path = "${path.module}/lambda_function.zip"
}

resource "aws_lambda_function" "main" {
  filename         = data.archive_file.lambda.output_path
  function_name    = "${var.environment}-${var.function_name}"
  role             = var.execution_role_arn
  handler          = var.handler
  source_code_hash = data.archive_file.lambda.output_base64sha256
  runtime          = var.runtime
  timeout          = var.timeout
  memory_size      = var.memory_size

  environment {
    variables = merge(
      {
        ENVIRONMENT     = var.environment
        DYNAMODB_TABLE  = var.dynamodb_table_name
        LOG_LEVEL       = var.log_level
        API_KEY_ENABLED = tostring(var.api_key_enabled)
      },
      var.api_key_enabled && var.api_key_value != "" ? { API_KEY = var.api_key_value } : {},
      var.environment_variables
    )
  }

  dynamic "vpc_config" {
    for_each = var.enable_vpc ? [1] : []
    content {
      subnet_ids         = var.subnet_ids
      security_group_ids = [var.security_group_id]
    }
  }

  tracing_config {
    mode = var.enable_xray ? "Active" : "PassThrough"
  }

  reserved_concurrent_executions = var.reserved_concurrent_executions

  tags = merge(
    var.tags,
    {
      Name        = "${var.environment}-${var.function_name}"
      Environment = var.environment
    }
  )

  depends_on = [
    data.archive_file.lambda
  ]
}

# CloudWatch Log Group with retention
resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${aws_lambda_function.main.function_name}"
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name        = "${var.environment}-${var.function_name}-logs"
      Environment = var.environment
    }
  )
}

# Lambda function alias for versioning
resource "aws_lambda_alias" "main" {
  name             = var.alias_name
  description      = "Alias for ${var.environment} environment"
  function_name    = aws_lambda_function.main.function_name
  function_version = var.publish ? aws_lambda_function.main.version : "$LATEST"
}
