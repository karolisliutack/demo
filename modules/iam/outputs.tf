output "lambda_execution_role_arn" {
  description = "ARN of Lambda execution role"
  value       = aws_iam_role.lambda_execution.arn
}

output "lambda_execution_role_name" {
  description = "Name of Lambda execution role"
  value       = aws_iam_role.lambda_execution.name
}

output "deployment_role_arn" {
  description = "ARN of deployment role for CI/CD"
  value       = aws_iam_role.deployment.arn
}

output "deployment_role_name" {
  description = "Name of deployment role"
  value       = aws_iam_role.deployment.name
}
