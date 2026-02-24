output "alb_arn" {
  value       = aws_lb.ha_alb.arn
  description = "ARN of the ALB"
}

output "alb_dns_name" { 
  value       = aws_lb.ha_alb.dns_name          # public DNS name of your ALB
  description = "DNS name of the ALB"
}

output "target_group_arn" {
  value       = aws_lb_target_group.ha_tg.arn
  description = "ARN of the target group"
}