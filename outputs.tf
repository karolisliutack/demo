output "api_endpoint" {
  description = "API Gateway endpoint URL"
  value       = module.api_gateway.api_endpoint
}

output "health_endpoint_url" {
  description = "Full URL for /health endpoint"
  value       = module.api_gateway.health_endpoint
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB table"
  value       = module.dynamodb.table_name
}

output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = module.lambda.function_name
}

output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = module.lambda.function_arn
}

output "kms_key_id" {
  description = "ID of the KMS encryption key"
  value       = module.kms.key_id
}

output "deployment_role_arn" {
  description = "ARN of the deployment role for CI/CD"
  value       = module.iam.deployment_role_arn
}

output "vpc_id" {
  description = "ID of the VPC (if enabled)"
  value       = var.enable_vpc ? module.vpc[0].vpc_id : null
}
