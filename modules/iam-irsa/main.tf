# ==============================================================================
# AWS Load Balancer Controller IRSA
# This role allows the ALB Ingress Controller inside EKS to create ALBs in your VPC.
# ==============================================================================
module "load_balancer_controller_irsa_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
  version = "~> 5.0"

  role_name = "${var.cluster_name}-alb-controller"
  attach_load_balancer_controller_policy = true

  oidc_providers = {
    ex = {
      provider_arn = var.oidc_provider_arn
      namespace_service_accounts = ["kube-system:aws-load-balancer-controller"]
    }
  }
}                                                         

# ==============================================================================
# Secrets Manager IRSA
# This role allows your microservice pods to fetch secrets from AWS Secrets Manager.
# ==============================================================================
module "secrets_manager_irsa_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
  version = "~> 5.0"

  role_name = "${var.cluster_name}-secrets-manager"

  role_policy_arns = {
    # Custom policy created below
    policy = aws_iam_policy.secrets_manager_policy.arn
  }

  oidc_providers = {
    ex = {
      provider_arn = var.oidc_provider_arn
      # Allow the default service account in the 'default' namespace to assume this role
      namespace_service_accounts = ["default:ecommerce-secrets-sa"]
    }
  }
}

resource "aws_iam_policy" "secrets_manager_policy" {
  name        = "${var.cluster_name}-secrets-manager-policy"
  description = "Policy to allow fetching secrets from Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Effect   = "Allow"
        Resource = "*" # In production, restrict this to the exact secret ARN
      },
    ]
  })
}
