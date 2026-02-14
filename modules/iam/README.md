# IAM Module

This module creates IAM roles and policies with least-privilege permissions for Lambda execution and CI/CD deployment.

## Features

- Lambda execution role with specific permissions (NO wildcards)
- CloudWatch Logs access (specific log group)
- DynamoDB write access (specific table)
- VPC permissions (if Lambda in VPC)
- KMS decrypt permissions
- Deployment role for GitHub Actions OIDC
- S3 deployment bucket access

## Usage

```hcl
module "iam" {
  source = "./modules/iam"

  environment          = "staging"
  aws_region           = "us-east-1"
  aws_account_id       = "123456789012"
  lambda_function_name = "staging-health-check-lambda"
  dynamodb_table_arn   = module.dynamodb.table_arn
  kms_key_arn          = module.kms.key_arn
  enable_vpc           = true
  subnet_ids           = module.vpc.private_subnet_ids
  security_group_id    = module.vpc.lambda_security_group_id
  github_repo          = "owner/repo"
  deployment_bucket    = "my-deployment-bucket"

  tags = {
    Project = "HealthCheck"
  }
}
```

## Outputs

- `lambda_execution_role_arn` - Lambda execution role ARN
- `deployment_role_arn` - Deployment role ARN for CI/CD
