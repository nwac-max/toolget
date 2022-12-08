resource "aws_lb" "gitlab_external" {
  count = var.elb_external_create ? 1 : 0

  name               = "${format("%.28s", var.prefix)}-int"
  load_balancer_type = "network"
  subnets            = coalesce(local.backend_subnet_ids, local.default_subnet_ids)

  enable_cross_zone_load_balancing = true
}

# GitLab Rails HTTP
resource "aws_lb_target_group" "http_ext_gitlab" {
  count = var.elb_external_create && var.gitlab_rails_node_count > 0 ? 1 : 0

  name     = "${format("%.15s", var.prefix)}-ext-gitlab-rails"
  port     = 80
  #target_type = "alb" Uncomment to connect to Application LB at port 443
  protocol = "TCP"
  vpc_id   = coalesce(local.vpc_id, local.default_vpc_id)

  health_check {
    path = "/-/health"
    port = 80
    healthy_threshold = 6
    unhealthy_threshold = 2
    timeout = 2
    interval = 5
    matcher = "200"
  }
} 

resource "aws_lb_target_group_attachment" "http_ext_gitlab_rails" {
  count = var.elb_external_create ? var.gitlab_rails_node_count : 0

  target_group_arn = aws_lb_target_group.http_ext_gitlab[0].arn
  target_id        = module.gitlab_rails.instance_ids[count.index]
## Uncomment below commands to connect to Internal ALB at port 80
  #target_id        = aws_lb.gitlab_frontend.arn 
  #port             = 80
}

resource "aws_lb_listener" "nlb-listener-http" {
  count = var.elb_external_create && var.gitlab_rails_node_count > 0 ? 1 : 0

  load_balancer_arn = aws_lb.gitlab_external[0].arn
  port              = 80
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.http_ext_gitlab[0].arn
  }
}

# GitLab Rails HTTPs

resource "aws_lb_target_group" "https_ext_gitlab" {
  count = var.elb_external_create && var.gitlab_rails_node_count > 0 ? 1 : 0
  name     = "${format("%.15s", var.prefix)}-ext-gitlab-rails"
  port     = 443
  protocol = "TCP"
  #target_type = "alb" Uncomment to connect to Application LB
  vpc_id   = coalesce(local.vpc_id, local.default_vpc_id)

  health_check {
    path = "/-/health"
    port = 443
    healthy_threshold = 6
    unhealthy_threshold = 2
    timeout = 2
    interval = 5
    matcher = "200"  # has to be HTTPS 200 or fails
  }
}

resource "aws_lb_target_group_attachment" "https_ext_gitlab_rails" {
  count = var.elb_internal_create ? var.gitlab_rails_node_count : 0
  target_group_arn = aws_lb_target_group.https_ext_gitlab[0].arn
  target_id        = module.gitlab_rails.instance_ids[count.index]
## Uncomment below commands to connect to Internal ALB at port 443
  #target_id        = aws_lb.gitlab_frontend.arn 
  #port             = 443
}

resource "aws_lb_listener" "nlb-listener-https" {
  count = var.elb_external_create && var.gitlab_rails_node_count > 0 ? 1 : 0

  load_balancer_arn = aws_lb.gitlab_external[0].arn
  port              = 443
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.https_ext_gitlab.arn
  }
}

# GitLab Rails Ssh

resource "aws_lb_target_group" "ssh_ext_gitlab" {
  count = var.elb_external_create && var.gitlab_rails_node_count > 0 ? 1 : 0
  name     = "${format("%.15s", var.prefix)}-ext-gitlab-rails"
  port     = 22
  protocol = "TCP"
  vpc_id   = coalesce(local.vpc_id, local.default_vpc_id)

  health_check {
    path = "/-/health"
    port = 22
    healthy_threshold = 6
    unhealthy_threshold = 2
    timeout = 2
    interval = 5
    matcher = "200"  # has to be HTTPS 200 or fails
  }
}

resource "aws_lb_target_group_attachment" "ssh_ext_gitlab_rails" {
  count = var.elb_internal_create ? var.gitlab_rails_node_count : 0
  target_group_arn = aws_lb_target_group.ssh_ext_gitlab[0].arn
  target_id        = module.gitlab_rails.instance_ids[count.index]
}

resource "aws_lb_listener" "nlb-listener-ssh" {
  count = var.elb_external_create && var.gitlab_rails_node_count > 0 ? 1 : 0

  load_balancer_arn = aws_lb.gitlab_external[0].arn
  port              = 2
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ssh_ext_gitlab.arn
  }
}
