# This secret will hold all the sensitive environment variables for the eCommerce platform.
resource "aws_secretsmanager_secret" "ecommerce_secrets" {
  name        = "${var.project_name}-production-secrets"
  description = "Production secrets for the eCommerce platform (Database, JWT, Stripe)"

  # Allow overwriting/deleting instantly for learning purposes. 
  # In true production, recovery_window_in_days is 7-30 days to prevent accidental deletion.
  recovery_window_in_days = 0  
}

# The actual secret values. We initialize it with dummy data that you can change later in the AWS Console.
resource "aws_secretsmanager_secret_version" "ecommerce_secrets_version" {
  secret_id     = aws_secretsmanager_secret.ecommerce_secrets.id
  secret_string = jsonencode({
    # We generate a random password for the database here, or pass it in.
    db_password        = var.db_password
    jwt_secret         = "c7nFoXaUHfnchEXkWGNtS2OyAzDlZXlCIIWLJxO/CoO+pC+kES8lvi43eWeZvvowXo9e0NfSB/Hv2zD4HCBEUw=="
    stripe_private_key = "sk_test_12345"
  })
}
