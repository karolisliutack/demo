# Production Environment Configuration

environment = "prod"
aws_region  = "us-east-1"

# KMS
kms_deletion_window = 30

# VPC (Bonus Feature)
enable_vpc           = true
vpc_cidr             = "10.1.0.0/16"
private_subnet_count = 2

# DynamoDB
dynamodb_billing_mode        = "PAY_PER_REQUEST"
enable_point_in_time_recovery = true

# Lambda
lambda_runtime     = "python3.11"
lambda_timeout     = 30
lambda_memory_size = 256  # More memory for production
lambda_log_level   = "WARNING"
enable_xray        = true  # X-Ray enabled in production
log_retention_days = 30    # Longer retention in production

# API Gateway
api_throttling_burst_limit = 200  # Higher limits for production
api_throttling_rate_limit  = 100
enable_request_validation  = true
enable_api_key             = true  # API key authentication in production

# Deployment
github_repo       = "your-org/your-repo"  # Update with your GitHub repo
deployment_bucket = "your-deployment-bucket-prod"  # Update with your S3 bucket
