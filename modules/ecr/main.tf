# Local variable to define all our microservices
locals {
  microservices = [
    "auth",
    "product",
    "order",
    "payment",
    "notification",
    "inventory"
  ]
}

# Create an ECR repository for each microservice
resource "aws_ecr_repository" "microservices" {
  for_each             = toset(local.microservices)
  name                 = "${var.project_name}-${each.key}-service"
  image_tag_mutability = "MUTABLE" # Good for CI/CD overwriting 'latest', but IMMUTABLE is safer in true prod

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Environment = "production"
    Service     = each.key
  }
}

# Automatically delete untagged or very old images to save money!
resource "aws_ecr_lifecycle_policy" "cleanup" {
  for_each   = aws_ecr_repository.microservices
  repository = each.value.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 30 images"
        selection = {
          tagStatus     = "any"
          countType     = "imageCountMoreThan"
          countNumber   = 30
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}
