variable "project_name" {
  type    = string
  default = "ecommerce"
}

variable "vpc_id" {
  description = "The VPC ID"
  type        = string
}

variable "eks_node_security_group_id" {
  description = "The security group ID of the EKS nodes to allow inbound traffic"
  type        = string
}

variable "private_subnets" {
  description = "List of private subnet IDs for the database"
  type        = list(string)
}

variable "db_password" {
  description = "The master password for Aurora"
  type        = string
  sensitive   = true
}
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}