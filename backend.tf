# Backend configuration for Terraform state
# Uncomment and configure after creating S3 bucket and DynamoDB table

# terraform {
#   backend "s3" {
#     bucket         = "your-terraform-state-bucket"
#     key            = "health-check-api/terraform.tfstate"
#     region         = "us-east-1"
#     encrypt        = true
#     dynamodb_table = "terraform-state-lock"
#   }
# }

# Instructions:
# 1. Create an S3 bucket for Terraform state storage
# 2. Enable versioning on the S3 bucket
# 3. Enable server-side encryption on the S3 bucket
# 4. Create a DynamoDB table named "terraform-state-lock" with partition key "LockID" (String)
# 5. Uncomment the backend configuration above and update bucket name
# 6. Run: terraform init -migrate-state
