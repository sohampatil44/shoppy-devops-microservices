output "vpc_id" {
  description = "The ID of the VPC. This is needed by the Security Group, ALB, and EC2 modules."
  value       = aws_vpc.main.id
}

output "public_subnets" {
  description = "A list of the public subnet IDs. The ALB needs this to span across multiple Availability Zones."
  value       = [aws_subnet.public_1.id, aws_subnet.public_2.id]
}
