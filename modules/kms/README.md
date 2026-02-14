# KMS Module

This module creates a KMS customer managed key for encryption with automatic key rotation enabled.

## Features

- Customer Managed Key (CMK) with automatic rotation
- KMS key alias for easier reference
- Configurable deletion window
- Environment-based naming

## Usage

```hcl
module "kms" {
  source = "./modules/kms"

  environment               = "staging"
  key_name                  = "health-check-key"
  deletion_window_in_days   = 30

  tags = {
    Project = "HealthCheck"
  }
}
```

## Outputs

- `key_id` - KMS key ID
- `key_arn` - KMS key ARN
- `alias_name` - KMS key alias
