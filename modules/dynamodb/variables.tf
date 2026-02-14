variable "environment" {
  description = "Environment name (staging, prod)"
  type        = string
}

variable "table_name" {
  description = "Name of the DynamoDB table"
  type        = string
  default     = "requests-db"
}

variable "billing_mode" {
  description = "DynamoDB billing mode (PROVISIONED or PAY_PER_REQUEST)"
  type        = string
  default     = "PAY_PER_REQUEST"
}

variable "hash_key" {
  description = "Hash key attribute name"
  type        = string
  default     = "request_id"
}

variable "kms_key_arn" {
  description = "ARN of KMS key for Server-Side Encryption"
  type        = string
}

variable "point_in_time_recovery" {
  description = "Enable point-in-time recovery"
  type        = bool
  default     = true
}

variable "ttl_enabled" {
  description = "Enable TTL for automatic item deletion"
  type        = bool
  default     = false
}

variable "ttl_attribute" {
  description = "Attribute name for TTL"
  type        = string
  default     = "ttl"
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
