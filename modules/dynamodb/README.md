# DynamoDB Module

This module creates a DynamoDB table with server-side encryption using KMS.

## Features

- Server-Side Encryption (SSE) with customer managed KMS key
- Point-in-time recovery enabled
- Global Secondary Index for timestamp queries
- Optional TTL configuration
- Support for both PAY_PER_REQUEST and PROVISIONED billing

## Usage

```hcl
module "dynamodb" {
  source = "./modules/dynamodb"

  environment             = "staging"
  table_name              = "requests-db"
  billing_mode            = "PAY_PER_REQUEST"
  kms_key_arn             = module.kms.key_arn
  point_in_time_recovery  = true

  tags = {
    Project = "HealthCheck"
  }
}
```

## Outputs

- `table_name` - DynamoDB table name
- `table_arn` - DynamoDB table ARN
- `table_id` - DynamoDB table ID
