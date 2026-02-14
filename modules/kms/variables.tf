variable "environment" {
  description = "Environment name (staging, prod)"
  type        = string
}

variable "key_name" {
  description = "Name of the KMS key"
  type        = string
  default     = "health-check-key"
}

variable "deletion_window_in_days" {
  description = "Number of days before KMS key deletion"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Additional tags for the KMS key"
  type        = map(string)
  default     = {}
}
