# ==============================================================================
# S3 Buckets for Frontend and Media
# ==============================================================================

# 1. Bucket for hosting the React/Vue static frontend
resource "aws_s3_bucket" "frontend" {
  bucket = "${var.project_name}-frontend-static-assets"
  
  # Allow destruction of non-empty bucket for learning purposes
  force_destroy = true 
}

resource "aws_s3_bucket_website_configuration" "frontend_hosting" {
  bucket = aws_s3_bucket.frontend.id

  index_document {
    suffix = "index.html"
  }
  error_document {
    key = "index.html" # For React/SPA routing
  }
}

# 2. Bucket for User/Product Media (Images, etc.)
resource "aws_s3_bucket" "media" {
  bucket = "${var.project_name}-user-media-assets"
  force_destroy = true
}

resource "aws_s3_bucket_cors_configuration" "media_cors" {
  bucket = aws_s3_bucket.media.id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["GET", "PUT", "POST"]
    allowed_origins = ["*"] # In prod, restrict this to your CloudFront domain!
    expose_headers  = ["ETag"]
    max_age_seconds = 3000
  }
}
