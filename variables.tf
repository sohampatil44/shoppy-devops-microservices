variable "aws_region" {
  description = "The AWS region to deploy resources into"
  type        = string
  default     = "us-east-1"
}

variable "db_password" {
  description = "The master password for the Aurora database (passed in via tfvars or env vars)"
  type        = string
  sensitive   = true
}
