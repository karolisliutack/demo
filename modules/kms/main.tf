resource "aws_kms_key" "main" {
  description             = "KMS key for ${var.environment} environment encryption"
  deletion_window_in_days = var.deletion_window_in_days
  enable_key_rotation     = true

  tags = merge(
    var.tags,
    {
      Name        = "${var.environment}-${var.key_name}"
      Environment = var.environment
    }
  )
}

resource "aws_kms_alias" "main" {
  name          = "alias/${var.environment}-${var.key_name}"
  target_key_id = aws_kms_key.main.key_id
}
