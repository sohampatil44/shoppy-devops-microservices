variable "vpc_id" {
  description = "The VPC ID"
  type        = string
}

variable "public_subnets" {
  description = "List of public subnets for the ASG to launch instances in"
  type        = list(string)
}

variable "security_group_id" {
  description = "The security group ID for the EC2 instances"
  type        = string
}

variable "target_group_arn" {
  description = "The ARN of the ALB target group to register instances with"
  type        = string
}

variable "key_name" {
  description = "The name of an existing SSH key pair in your AWS account"
  type        = string
  default     = "devops-key" # Make sure to create this key pair in AWS before applying!
}
