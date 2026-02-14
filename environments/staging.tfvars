# Staging Environment Configuration

environment = "staging"
aws_region  = "us-east-1"

# KMS
kms_deletion_window = 30

# VPC (Bonus Feature)
enable_vpc           = true
vpc_cidr             = "10.0.0.0/16"
private_subnet_count = 2

# DynamoDB
dynamodb_billing_mode        = "PAY_PER_REQUEST"
enable_point_in_time_recovery = true

# Lambda
lambda_runtime     = "python3.11"
lambda_timeout     = 30
lambda_memory_size = 128
lambda_log_level   = "INFO"
enable_xray        = false
log_retention_days = 7

# API Gateway
api_throttling_burst_limit = 100
api_throttling_rate_limit  = 50
enable_request_validation  = true
enable_api_key             = false

# Deployment
github_repo       = "your-org/your-repo"  # Update with your GitHub repo
deployment_bucket = "your-deployment-bucket-staging"  # Update with your S3 bucket
