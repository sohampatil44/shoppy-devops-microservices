terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source = "./modules/vpc"
}

module "security_group" {
  source = "./modules/security-group"
  vpc_id = module.vpc.vpc_id
}

module "eks" {
  source          = "./modules/eks"
  cluster_name    = "ecommerce-eks-cluster"
  vpc_id          = module.vpc.vpc_id
  private_subnets = module.vpc.private_subnets
}

module "iam_irsa" {
  source            = "./modules/iam-irsa"
  cluster_name      = "ecommerce-eks-cluster"
  oidc_provider_arn = module.eks.oidc_provider_arn
}

module "secrets_manager" {
  source       = "./modules/secrets-manager"
  project_name = "ecommerce"
  db_password  = var.db_password
}

module "ecr" {
  source       = "./modules/ecr"
  project_name = "ecommerce"
}

module "s3" {
  source       = "./modules/s3"
  project_name = "ecommerce"
}

module "aurora" {
  source          = "./modules/rds-aurora"
  project_name    = "ecommerce"
  vpc_id                     = module.vpc.vpc_id
  eks_node_security_group_id = module.eks.node_security_group_id
  private_subnets            = module.vpc.private_subnets
  db_password     = var.db_password
}

# CloudFront Distribution for Edge Caching (Frontend & Backend Routing)
locals {
  s3_origin_id  = "ecommerce-frontend-s3-origin"
  alb_origin_id = "ecommerce-backend-alb-origin"
}

# We need an OAI so CloudFront can securely read from the private S3 bucket
resource "aws_cloudfront_origin_access_identity" "frontend_oai" {
  comment = "OAI for ecommerce frontend bucket"
}

# Attach policy to S3 bucket to allow CloudFront to read it
resource "aws_s3_bucket_policy" "frontend_bucket_policy" {
  bucket = module.s3.frontend_bucket_name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = "s3:GetObject"
        Effect   = "Allow"
        Resource = "arn:aws:s3:::${module.s3.frontend_bucket_name}/*"
        Principal = {
          AWS = aws_cloudfront_origin_access_identity.frontend_oai.iam_arn
        }
      }
    ]
  })
}

resource "aws_cloudfront_distribution" "cdn" {
  enabled             = true
  default_root_object = "index.html"

  # 1. ORIGIN: The S3 Bucket (Frontend)
  origin {
    domain_name = module.s3.frontend_bucket_website_endpoint
    origin_id   = local.s3_origin_id

    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.frontend_oai.cloudfront_access_identity_path
    }
  }

  # 2. ORIGIN: The ALB (Backend APIs)
  origin {
    # Dummy placeholder! This will be updated by GitHub Actions after Kubernetes creates the ALB!
    domain_name = "dummy-alb-domain-to-be-updated.us-east-1.elb.amazonaws.com" 
    origin_id   = local.alb_origin_id
    
    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only" # We use HTTP because we don't have a domain for ALB SSL
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  # Default Route: Send everything to S3 (React App)
  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = local.s3_origin_id

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
  }

  # API Route: Send /api/* to the Kubernetes ALB
  ordered_cache_behavior {
    path_pattern     = "/api/*"
    allowed_methods  = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods   = ["GET", "HEAD", "OPTIONS"]
    target_origin_id = local.alb_origin_id

    forwarded_values {
      query_string = true
      headers      = ["*"] # Forward all headers (auth tokens, etc) to backend
      cookies {
        forward = "all"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 0 # Don't cache API responses!
    max_ttl                = 0
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true # Free *.cloudfront.net SSL!
  }

  # THIS IS CRITICAL FOR YOUR GITHUB ACTIONS SCRIPT!
  # It tells Terraform: "Create it with the dummy placeholder first. But when the CI/CD script 
  # injects the real ALB URL later, DO NOT overwrite it if I run 'terraform apply' again!"
  lifecycle {
    ignore_changes = [
      origin,
    ]
  }
}
