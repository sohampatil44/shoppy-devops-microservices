output "alb_public_dns" {
  description = "The public DNS name of the Load Balancer"
  value       = module.alb.alb_dns_name
}
