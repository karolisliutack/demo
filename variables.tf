variable "environment" {
  description = "Environment name (staging, prod)"
  type        = string
}

variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

# KMS Variables
variable "kms_deletion_window" {
  description = "Number of days before KMS key deletion"
  type        = number
  default     = 30
}

# VPC Variables
variable "enable_vpc" {
  description = "Enable VPC for Lambda (bonus feature)"
  type        = bool
  default     = true
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "private_subnet_count" {
  description = "Number of private subnets"
  type        = number
  default     = 2
}

# DynamoDB Variables
variable "dynamodb_billing_mode" {
  description = "DynamoDB billing mode (PROVISIONED or PAY_PER_REQUEST)"
  type        = string
  default     = "PAY_PER_REQUEST"
}

variable "enable_point_in_time_recovery" {
  description = "Enable point-in-time recovery for DynamoDB"
  type        = bool
  default     = true
}

# Lambda Variables
variable "lambda_runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "python3.11"
}

variable "lambda_timeout" {
  description = "Lambda timeout in seconds"
  type        = number
  default     = 30
}

variable "lambda_memory_size" {
  description = "Lambda memory size in MB"
  type        = number
  default     = 128
}

variable "lambda_log_level" {
  description = "Lambda log level"
  type        = string
  default     = "INFO"
}

variable "enable_xray" {
  description = "Enable AWS X-Ray tracing"
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}

# API Gateway Variables
variable "api_throttling_burst_limit" {
  description = "API Gateway throttling burst limit (DDoS prevention)"
  type        = number
  default     = 100
}

variable "api_throttling_rate_limit" {
  description = "API Gateway throttling rate limit (requests per second)"
  type        = number
  default     = 50
}

variable "enable_request_validation" {
  description = "Enable API Gateway request validation (bonus)"
  type        = bool
  default     = true
}

variable "enable_api_key" {
  description = "Enable API key authentication (bonus)"
  type        = bool
  default     = false
}

# IAM/Deployment Variables
variable "github_repo" {
  description = "GitHub repository in format 'owner/repo'"
  type        = string
}

variable "deployment_bucket" {
  description = "S3 bucket for deployment artifacts"
  type        = string
}
