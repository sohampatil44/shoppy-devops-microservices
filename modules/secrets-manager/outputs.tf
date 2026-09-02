output "secret_arn" {
  description = "The ARN of the secrets manager secret"
  value       = aws_secretsmanager_secret.ecommerce_secrets.arn
}

output "secret_name" {
  description = "The name of the secrets manager secret"
  value       = aws_secretsmanager_secret.ecommerce_secrets.name
}
