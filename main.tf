# Data sources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# Local values
locals {
  common_tags = {
    Project     = "HealthCheckAPI"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# KMS Module - Customer Managed Key for encryption
module "kms" {
  source = "./modules/kms"

  environment               = var.environment
  key_name                  = "health-check-key"
  deletion_window_in_days   = var.kms_deletion_window

  tags = local.common_tags
}

# VPC Module - Bonus: Lambda in VPC
module "vpc" {
  count  = var.enable_vpc ? 1 : 0
  source = "./modules/vpc"

  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  private_subnet_count = var.private_subnet_count
  aws_region           = data.aws_region.current.name

  tags = local.common_tags
}

# DynamoDB Module - Requests database with SSE
module "dynamodb" {
  source = "./modules/dynamodb"

  environment             = var.environment
  table_name              = "requests-db"
  billing_mode            = var.dynamodb_billing_mode
  kms_key_arn             = module.kms.key_arn
  point_in_time_recovery  = var.enable_point_in_time_recovery

  tags = local.common_tags
}

# IAM Module - Roles and policies with least privilege
module "iam" {
  source = "./modules/iam"

  environment          = var.environment
  aws_region           = data.aws_region.current.name
  aws_account_id       = data.aws_caller_identity.current.account_id
  lambda_function_name = "${var.environment}-health-check-lambda"
  dynamodb_table_arn   = module.dynamodb.table_arn
  kms_key_arn          = module.kms.key_arn
  enable_vpc           = var.enable_vpc
  subnet_ids           = var.enable_vpc ? module.vpc[0].private_subnet_ids : []
  security_group_id    = var.enable_vpc ? module.vpc[0].lambda_security_group_id : ""
  github_repo          = var.github_repo
  deployment_bucket    = var.deployment_bucket

  tags = local.common_tags
}

# Lambda Module - Health check function
module "lambda" {
  source = "./modules/lambda"

  environment          = var.environment
  function_name        = "health-check-lambda"
  source_dir           = "${path.root}/lambda"
  handler              = "health_check.lambda_handler"
  runtime              = var.lambda_runtime
  timeout              = var.lambda_timeout
  memory_size          = var.lambda_memory_size
  execution_role_arn   = module.iam.lambda_execution_role_arn
  dynamodb_table_name  = module.dynamodb.table_name
  log_level            = var.lambda_log_level
  enable_vpc           = var.enable_vpc
  subnet_ids           = var.enable_vpc ? module.vpc[0].private_subnet_ids : []
  security_group_id    = var.enable_vpc ? module.vpc[0].lambda_security_group_id : ""
  enable_xray          = var.enable_xray
  log_retention_days   = var.log_retention_days
  publish              = true
  alias_name           = "live"
  api_key_enabled      = var.enable_api_key

  tags = local.common_tags

  depends_on = [
    module.iam
  ]
}

# API Gateway Module - HTTP API with throttling
module "api_gateway" {
  source = "./modules/api_gateway"

  environment            = var.environment
  api_name               = "health-api"
  lambda_invoke_arn      = module.lambda.function_invoke_arn
  lambda_function_name   = module.lambda.function_name
  throttling_burst_limit = var.api_throttling_burst_limit
  throttling_rate_limit  = var.api_throttling_rate_limit
  log_retention_days     = var.log_retention_days

  tags = local.common_tags
}
