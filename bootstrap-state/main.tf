provider "aws" {
  region = "us-east-1"
}

# 1. S3 Bucket for Terraform State
resource "aws_s3_bucket" "terraform_state" {
  bucket = "ecommerce-terraform-state-bucket-967533" # Must be globally unique
  
  # Prevent accidental deletion of this state bucket!
  lifecycle {
    prevent_destroy = false # Set to true for real production
  }
}

# Enable Versioning so you can rollback state if you make a mistake
resource "aws_s3_bucket_versioning" "enabled" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

# 2. DynamoDB Table for State Locking
resource "aws_dynamodb_table" "terraform_locks" {
  name         = "ecommerce-terraform-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}
