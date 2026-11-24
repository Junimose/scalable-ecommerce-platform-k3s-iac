locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
  }

  # HTTP only (no domain/certificate)
  listeners = {
    http = {
      port     = var.alb_port
      protocol = "HTTP"
    }
  }
}

resource "aws_lb" "ecomerce-dev-alb" {
  name                       = "${var.project_name}-alb"
  load_balancer_type         = "application"
  internal                   = false
  security_groups            = [var.alb_security_group_id]
  subnets                    = var.public_subnet_ids
  drop_invalid_header_fields = true

  tags = merge(local.common_tags, { Name = "${var.project_name}-alb" })
}

resource "aws_lb_target_group" "ecomerce-dev-tg" {
  name        = "${var.project_name}-tg"
  port        = var.nodeport
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = var.vpc_id

  health_check {
    path     = var.health_check_path
    port     = "traffic-port"
    protocol = "HTTP"
    matcher  = var.health_check_matcher
  }

  tags = merge(local.common_tags, { Name = "${var.project_name}-tg" })
}

resource "aws_lb_target_group_attachment" "ecomerce-dev-tg-workers" {
  for_each = var.worker_instance_ids

  target_group_arn = aws_lb_target_group.ecomerce-dev-tg.arn
  target_id        = each.value
  port             = var.nodeport
}

resource "aws_lb_listener" "ecomerce-dev-listener" {
  for_each = local.listeners

  load_balancer_arn = aws_lb.ecomerce-dev-alb.arn
  port              = each.value.port
  protocol          = each.value.protocol

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ecomerce-dev-tg.arn
  }

  tags = merge(local.common_tags, { Name = "${var.project_name}-listener-${each.key}" })
}