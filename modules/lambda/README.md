# Lambda Module

This module creates an AWS Lambda function with CloudWatch logging, VPC support, and versioning.

## Features

- Lambda function with automatic packaging from source directory
- CloudWatch Logs with configurable retention
- VPC configuration support
- AWS X-Ray tracing support
- Function versioning and aliasing
- Environment variables management
- Configurable concurrency limits

## Usage

```hcl
module "lambda" {
  source = "./modules/lambda"

  environment          = "staging"
  function_name        = "health-check-lambda"
  source_dir           = "${path.root}/lambda"
  handler              = "health_check.lambda_handler"
  runtime              = "python3.11"
  timeout              = 30
  memory_size          = 128
  execution_role_arn   = module.iam.lambda_execution_role_arn
  dynamodb_table_name  = module.dynamodb.table_name
  enable_vpc           = true
  subnet_ids           = module.vpc.private_subnet_ids
  security_group_id    = module.vpc.lambda_security_group_id
  log_retention_days   = 7

  tags = {
    Project = "HealthCheck"
  }
}
```

## Outputs

- `function_name` - Lambda function name
- `function_arn` - Lambda function ARN
- `function_invoke_arn` - Invoke ARN for API Gateway
