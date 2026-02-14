# API Gateway Module

This module creates an AWS API Gateway HTTP API with throttling, logging, and Lambda integration.

## Features

- HTTP API Gateway
- Throttling for DDoS prevention (configurable burst and rate limits)
- CloudWatch Logs with access logging
- CORS configuration
- Lambda proxy integration
- GET and POST routes for /health endpoint
- Request validation support (bonus)
- API key authentication support (bonus)

## Usage

```hcl
module "api_gateway" {
  source = "./modules/api_gateway"

  environment            = "staging"
  api_name               = "health-api"
  lambda_invoke_arn      = module.lambda.function_invoke_arn
  lambda_function_name   = module.lambda.function_name
  throttling_burst_limit = 100
  throttling_rate_limit  = 50
  log_retention_days     = 7
  enable_request_validation = true

  tags = {
    Project = "HealthCheck"
  }
}
```

## Outputs

- `api_endpoint` - API Gateway endpoint URL
- `health_endpoint` - Full /health endpoint URL
- `stage_invoke_url` - Stage invoke URL
