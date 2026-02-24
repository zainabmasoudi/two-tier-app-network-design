output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.ha_vpc.id
  
}

output "public_subnet_ids" {
    description = "list of all public subnet IDs"
    value       = [for n in aws_subnet.public_subnet: n.id]
}

output "private_subnet_ids" {
    description = "list of all private subnets IDs"
    value       = [for n in aws_subnet.private_subnet : n.id]
}

output "availability_zones" {
    description = "list of all available zones"
    value       = var.availability_zones
}
