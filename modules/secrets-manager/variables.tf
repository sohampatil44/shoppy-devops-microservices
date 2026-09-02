variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "ecommerce"
}

variable "db_password" {
  description = "The database password to store in secrets manager"
  type        = string
  sensitive   = true
}
