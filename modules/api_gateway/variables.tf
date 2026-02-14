variable "environment" {
  description = "Environment name (staging, prod)"
  type        = string
}

variable "api_name" {
  description = "Name of the API Gateway"
  type        = string
  default     = "health-api"
}

variable "stage_name" {
  description = "Stage name for API Gateway"
  type        = string
  default     = "$default"
}

variable "lambda_invoke_arn" {
  description = "Invoke ARN of the Lambda function"
  type        = string
}

variable "lambda_function_name" {
  description = "Name of the Lambda function"
  type        = string
}

variable "throttling_burst_limit" {
  description = "Throttling burst limit (DDoS prevention)"
  type        = number
  default     = 100
}

variable "throttling_rate_limit" {
  description = "Throttling rate limit in requests per second"
  type        = number
  default     = 50
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}

variable "cors_allow_origins" {
  description = "CORS allowed origins"
  type        = list(string)
  default     = ["*"]
}

variable "cors_allow_methods" {
  description = "CORS allowed methods"
  type        = list(string)
  default     = ["GET", "POST", "OPTIONS"]
}

variable "cors_allow_headers" {
  description = "CORS allowed headers"
  type        = list(string)
  default     = ["Content-Type", "X-API-Key"]
}

variable "cors_max_age" {
  description = "CORS max age in seconds"
  type        = number
  default     = 300
}

variable "enable_request_validation" {
  description = "Enable request validation (bonus feature)"
  type        = bool
  default     = true
}

variable "enable_api_key" {
  description = "Enable API key authentication (bonus feature, validated at Lambda level)"
  type        = bool
  default     = false
}

variable "api_key_value" {
  description = "API key value for authentication (stored in SSM Parameter Store in production)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
