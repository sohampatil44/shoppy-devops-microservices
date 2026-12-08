terraform {
  backend "s3" {
    bucket         = "ecommerce-terraform-state-bucket-967533" 
    key            = "global/s3/terraform.tfstate"
    region         = "us-east-1" 
    dynamodb_table = "ecommerce-terraform-locks"
    encrypt        = true
  }
}