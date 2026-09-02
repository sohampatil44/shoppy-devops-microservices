output "alb_controller_iam_role_arn" {
  description = "IAM Role ARN for the AWS Load Balancer Controller"
  value       = module.load_balancer_controller_irsa_role.iam_role_arn
}

output "secrets_manager_iam_role_arn" {
  description = "IAM Role ARN for Secrets Manager access"
  value       = module.secrets_manager_irsa_role.iam_role_arn
}
