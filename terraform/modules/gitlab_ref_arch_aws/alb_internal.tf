#Internal Application LB
resource "aws_lb" "gitlab_frontend" {
  name               =  "${format("%.28s", var.prefix)}-gitlab-frontend"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.lb_sg.id]
  subnets            = coalesce(local.backend_subnet_ids, local.default_subnet_ids)
  enable_deletion_protection = true
}

#Application Load Balancer to Rails
resource "aws_lb_target_group" "gitlab_frontend_http" {
  name     = "${format("%.15s", var.prefix)}-gitlab-frontend-http"
  port     = 80
  protocol = "HTTP"
  vpc_id   = coalesce(local.vpc_id, local.default_vpc_id)

  health_check {
    path = "/-/health"
    port = 80
    healthy_threshold = 6
    unhealthy_threshold = 2
    timeout = 2
    interval = 5
    matcher = "200"  # has to be HTTP 200 or fails
  }
}

resource "aws_lb_target_group" "gitlab_frontend_https" {
  name     = "${format("%.15s", var.prefix)}-gitlab-frontend-htpps"
  port     = 443
  protocol = "HTTPS"
  vpc_id   = coalesce(local.vpc_id, local.default_vpc_id)

  health_check {
    path = "/-/health"
    port = 443
    healthy_threshold = 6
    unhealthy_threshold = 2
    timeout = 2
    interval = 5
    matcher = "200"  # has to be HTTP 200 or fails
  }
}

resource "aws_lb_target_group_attachment" "gitlab_frontend_http" {
  target_group_arn = aws_lb_target_group.gitlab_frontend_http.arn
  target_id        = aws_lb.gitlab_frontend.arn
  port             = 80
}


resource "aws_lb_target_group_attachment" "gitlab_frontend_https" {
  target_group_arn = aws_lb_target_group.gitlab_frontend_https.arn
  target_id        = aws_lb.gitlab_frontend.arn
  port             = 443
}

# listeners 
resource "aws_lb_listener" "alb-http" {
 load_balancer_arn = aws_lb.gitlab_frontend.arn
 port              = 80
 protocol          = "HTTP"

 default_action {
   type             = "forward"
   target_group_arn = aws_lb_target_group.gitlab_frontend.arn
 }
}

resource "aws_lb_listener" "alb-https" {
  load_balancer_arn = aws_lb.gitlab_frontend.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = var.alb_ssl_policy
  certificate_arn   = var.alb_cert_arn
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.gitlab_frontend.arn
  }
}

