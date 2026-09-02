output "cloudfront_domain_name" {
  description = "The public DNS name of the CloudFront distribution"
  value       = aws_cloudfront_distribution.cdn.domain_name
}
