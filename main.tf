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

# CloudFront Distribution for Edge Caching
resource "aws_cloudfront_distribution" "cdn" {
  enabled = true

  origin {
    # In a real setup you'd point to the EC2 Public IP or MetalLB load balancer.
    # We will use the Auto Scaling Group instances or an Elastic IP here eventually.
    # For now, we will create a placeholder pointing to the EC2 instance dynamically
    # Note: CloudFront usually requires a fixed DNS name for the origin. We'll use the ASG.
    domain_name = "example-domain-name" # Will be updated in implementation
    origin_id   = "ecommerce-ec2-origin"
    
    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "ecommerce-ec2-origin"

    forwarded_values {
      query_string = true
      cookies {
        forward = "all"
      }
    }

    viewer_protocol_policy = "allow-all"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}
