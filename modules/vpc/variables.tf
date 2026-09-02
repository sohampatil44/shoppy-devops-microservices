

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "ecommerce"
}

variable "cluster_name" {
  description = "Name of the EKS cluster (used for tagging subnets)"
  type        = string
  default     = "ecommerce-eks-cluster"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_1_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "public_subnet_2_cidr" {
  type    = string
  default = "10.0.2.0/24"
}

variable "private_subnet_1_cidr" {
  type    = string
  default = "10.0.10.0/24"
}

variable "private_subnet_2_cidr" {
  type    = string
  default = "10.0.11.0/24"
}
