# VPC Module

This module creates a VPC with private subnets for Lambda functions, including VPC endpoints for DynamoDB access without internet gateway.

## Features

- VPC with configurable CIDR
- Private subnets across multiple AZs
- Security group for Lambda with HTTPS egress
- VPC endpoint for DynamoDB (Gateway endpoint)
- No NAT Gateway required (cost optimization)

## Usage

```hcl
module "vpc" {
  source = "./modules/vpc"

  environment          = "staging"
  vpc_cidr             = "10.0.0.0/16"
  private_subnet_count = 2
  aws_region           = "us-east-1"

  tags = {
    Project = "HealthCheck"
  }
}
```

## Outputs

- `vpc_id` - VPC ID
- `private_subnet_ids` - Private subnet IDs
- `lambda_security_group_id` - Security group for Lambda
