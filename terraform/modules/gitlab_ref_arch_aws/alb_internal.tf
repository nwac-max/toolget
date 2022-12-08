#Internal Application LB
resource "aws_lb" "gitlab_frontend" {
  count = var.alb_internal_create ? 1 : 0
  name               =  "${format("%.28s", var.prefix)}-gitlab-frontend"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.lb_sg.id]
  subnets            = coalesce(local.backend_subnet_ids, local.default_subnet_ids)
  enable_deletion_protection = true
}

#Application Load Balancer to Rails
resource "aws_lb_target_group" "gitlab_frontend_http" {
  count = var.alb_internal_create && var.gitlab_rails_node_count > 0 ? 1 : 0
  name     = "${format("%.15s", var.prefix)}-alb-http"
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

# resource "aws_lb_target_group" "gitlab_frontend_https" {
# count = var.alb_internal_create && var.gitlab_rails_node_count > 0 ? 1 : 0

#   name     = "${format("%.15s", var.prefix)}-gitlab-frontend-htpps"
#   port     = 443
#   protocol = "HTTPS"
#   vpc_id   = coalesce(local.vpc_id, local.default_vpc_id)

#   health_check {
#     path = "/-/health"
#     port = 443
#     healthy_threshold = 6
#     unhealthy_threshold = 2
#     timeout = 2
#     interval = 5
#     matcher = "200"  # has to be HTTP 200 or fails
#   }
# }

resource "aws_lb_target_group_attachment" "gitlab_frontend_http" {
  count = var.alb_internal_create ? var.gitlab_rails_node_count : 0
  target_group_arn = aws_lb_target_group.gitlab_frontend_http[0].arn
  target_id        = module.gitlab_rails.instance_ids[count.index]
  #port             = 80
}


# resource "aws_lb_target_group_attachment" "gitlab_frontend_https" {
#   count = var.alb_internal_create ? var.gitlab_rails_node_count : 0
#   target_group_arn = aws_lb_target_group.gitlab_frontend_https[0].arn
#   target_id        = module.gitlab_rails.instance_ids[count.index]
#   port             = 443
# }

# listeners 
resource "aws_lb_listener" "alb-http" {
 count = var.alb_internal_create && var.gitlab_rails_node_count > 0 ? 1 : 0
 load_balancer_arn = aws_lb.gitlab_frontend[0].arn
 port              = 80
 protocol          = "HTTP"

 default_action {
   type             = "forward"
   target_group_arn = aws_lb_target_group.gitlab_internal_gitlab_rails[0].arn
 }
## Uncommet for redirect
#    default_action {
#     type = "redirect"

#     redirect {
#       port        = "443"
#       protocol    = "HTTPS"
#       status_code = "HTTP_301"
#     }
#   }
}

# resource "aws_lb_listener" "alb-https" {
#   count = var.alb_internal_create && var.gitlab_rails_node_count > 0 ? 1 : 0
#   load_balancer_arn = aws_lb.gitlab_frontend.arn
#   port              = 443
#   protocol          = "HTTPS"
#   ssl_policy        = var.alb_ssl_policy
#   certificate_arn   = var.alb_cert_arn
#   default_action {
#     type             = "forward"
#     target_group_arn = aws_lb_target_group.gitlab_internal_gitlab_rails[0].arn
#   }
# }

