variable "environment" {
  description = "Environment name (staging, prod)"
  type        = string
}

variable "function_name" {
  description = "Name of the Lambda function"
  type        = string
  default     = "health-check-lambda"
}

variable "source_dir" {
  description = "Path to Lambda function source code directory"
  type        = string
}

variable "handler" {
  description = "Lambda function handler"
  type        = string
  default     = "health_check.lambda_handler"
}

variable "runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "python3.11"
}

variable "timeout" {
  description = "Lambda function timeout in seconds"
  type        = number
  default     = 30
}

variable "memory_size" {
  description = "Lambda function memory size in MB"
  type        = number
  default     = 128
}

variable "execution_role_arn" {
  description = "ARN of Lambda execution role"
  type        = string
}

variable "dynamodb_table_name" {
  description = "Name of DynamoDB table"
  type        = string
}

variable "log_level" {
  description = "Log level for Lambda function"
  type        = string
  default     = "INFO"
}

variable "environment_variables" {
  description = "Additional environment variables"
  type        = map(string)
  default     = {}
}

variable "enable_vpc" {
  description = "Enable VPC configuration for Lambda"
  type        = bool
  default     = false
}

variable "subnet_ids" {
  description = "List of subnet IDs for Lambda VPC configuration"
  type        = list(string)
  default     = []
}

variable "security_group_id" {
  description = "Security group ID for Lambda"
  type        = string
  default     = ""
}

variable "enable_xray" {
  description = "Enable AWS X-Ray tracing"
  type        = bool
  default     = false
}

variable "reserved_concurrent_executions" {
  description = "Reserved concurrent executions for Lambda"
  type        = number
  default     = -1
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}

variable "publish" {
  description = "Publish Lambda function version"
  type        = bool
  default     = false
}

variable "alias_name" {
  description = "Alias name for Lambda function"
  type        = string
  default     = "live"
}

variable "api_key_enabled" {
  description = "Enable API key authentication"
  type        = bool
  default     = false
}

variable "api_key_value" {
  description = "API key value for authentication"
  type        = string
  default     = ""
  sensitive   = true
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
