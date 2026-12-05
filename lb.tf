resource "aws_lb" "vault" { // Deletion protection needed. Enable logging.
  enable_deletion_protection = var.enable_deletion_protection
  internal                   = var.internal_lb
  name                       = var.name
  security_groups            = [aws_security_group.sg-vault-lb.id]
  subnets                    = data.aws_subnets.public.ids
}

# health_check_logs

resource "aws_lb_target_group" "vault" {
  name        = var.name
  port        = 8200
  protocol    = "HTTPS"
  vpc_id      = var.vpc_id
  target_type = "instance"

  health_check {
    enabled             = true
    interval            = 10
    port                = 8200
    path                = "/v1/sys/health"
    protocol            = "HTTPS"
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }
}

resource "aws_lb_listener" "alb_http" {
  load_balancer_arn = aws_lb.vault.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      host        = var.domain_name
      port        = 443
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_listener" "alb_https" {
  load_balancer_arn = aws_lb.vault.arn
  port              = 443
  protocol          = "HTTPS"
  certificate_arn   = aws_acm_certificate.vault.arn
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.vault.arn
  }
}

resource "aws_lb_target_group_attachment" "vault" {
  target_group_arn = aws_lb_target_group.vault.arn
  target_id        = aws_instance.vault.id
}
