output "frontend_bucket_name" {
  value = aws_s3_bucket.frontend.bucket
}

output "frontend_bucket_website_endpoint" {
  value = aws_s3_bucket_website_configuration.frontend_hosting.website_endpoint
}

output "media_bucket_name" {
  value = aws_s3_bucket.media.bucket
}
