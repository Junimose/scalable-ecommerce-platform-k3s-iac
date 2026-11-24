output "alb_arn" {
  value = aws_lb.ecomerce-dev-alb.arn
}

output "alb_dns_name" {
  value = aws_lb.ecomerce-dev-alb.dns_name
}

output "alb_zone_id" {
  value = aws_lb.ecomerce-dev-alb.zone_id
}

output "alb_arn_suffix" {
  value = aws_lb.ecomerce-dev-alb.arn_suffix
}

output "target_group_arn" {
  value = aws_lb_target_group.ecomerce-dev-tg.arn
}

output "target_group_arn_suffix" {
  value = aws_lb_target_group.ecomerce-dev-tg.arn_suffix
}