resource "aws_dynamodb_table" "main" {
  name         = "${var.environment}-${var.table_name}"
  billing_mode = var.billing_mode
  hash_key     = var.hash_key

  attribute {
    name = var.hash_key
    type = "S"
  }

  # Server-Side Encryption with Customer Managed KMS Key
  server_side_encryption {
    enabled     = true
    kms_key_arn = var.kms_key_arn
  }

  point_in_time_recovery {
    enabled = var.point_in_time_recovery
  }

  ttl {
    enabled        = var.ttl_enabled
    attribute_name = var.ttl_attribute
  }

  tags = merge(
    var.tags,
    {
      Name        = "${var.environment}-${var.table_name}"
      Environment = var.environment
    }
  )
}
