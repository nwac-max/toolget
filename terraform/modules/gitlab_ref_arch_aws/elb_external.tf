# ELB Security Group
resource "aws_security_group" "elb_sg" {
  name        = "elb-security-group"
  description = "Security group for ELB"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Consider restricting this to specific IP ranges
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Elb-security-group"
  }
}

##Network Load balancer
resource "aws_lb" "gitlab_external" {
  count = var.elb_external_create ? 1 : 0

  name               = "${format("%.28s", var.prefix)}-ext-nlb"
  load_balancer_type = "network"
  subnets            = ["subnet-0fa5b7d238d6ce123","subnet-079a39fac476c10f0"]  
  security_groups = [aws_security_group.elb_sg.id, aws_security_group.gitlab_internal_networking.id]
  enable_cross_zone_load_balancing = true
}


##GitLab Rails HTTP
resource "aws_lb_target_group" "http_ext_gitlab" {
  count = var.elb_external_create && var.gitlab_rails_node_count > 0 ? 1 : 0

  name     = "${format("%.15s", var.prefix)}-http-ext-gitlab"
  port     = 80
  protocol = "TCP"
 #  target_type = "alb" # Uncomment to connect to Application LB
  vpc_id   = coalesce(var.vpc_id)

  health_check {
    enabled = true
    protocol = "TCP"
    interval            = 10
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
} 

resource "aws_lb_target_group_attachment" "http_ext_gitlab_rails" {
  count = var.elb_external_create ? var.gitlab_rails_node_count : 0

  target_group_arn = aws_lb_target_group.http_ext_gitlab[0].arn
  target_id        = module.gitlab_rails.instance_ids[count.index]
  port             = 80
}

resource "aws_lb_listener" "nlb-listener-http" {
  count = var.elb_external_create && var.gitlab_rails_node_count > 0 ? 1 : 0

  load_balancer_arn = aws_lb.gitlab_external[0].arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.http_ext_gitlab[0].arn
  }
}

# ##GitLab Rails HTTPs
# resource "aws_lb_target_group" "https_ext_gitlab" {
#   count = var.elb_external_create && var.gitlab_rails_node_count > 0 ? 1 : 0
#   name     = "${format("%.15s", var.prefix)}-ext-gitlab-rails"
#   port     = 443
#   protocol = "TCP"
#  #  target_type = "alb" # Uncomment to connect to Application LB
#  # vpc_id   = coalesce(local.vpc_id, local.default_vpc_id)
#   vpc_id   = coalesce(var.vpc_id)

#   health_check {
#     enabled = true
#     protocol = "HTTPS"
#     interval            = 10
#     healthy_threshold   = 2
#     unhealthy_threshold = 2
#   }
# }

# resource "aws_lb_target_group_attachment" "https_ext_gitlab_rails" {
#   count = var.elb_external_create ? var.gitlab_rails_node_count : 0
#   target_group_arn = aws_lb_target_group.https_ext_gitlab[0].arn
#   target_id        = module.gitlab_rails.instance_ids[count.index]
# # Uncomment below commands to connect to Internal ALB at port 443
# #  target_id        = aws_lb.gitlab_frontend.arn 
#   port             = 443
# }

# resource "aws_lb_listener" "nlb-listener-https" {
#   count = var.elb_external_create && var.gitlab_rails_node_count > 0 ? 1 : 0

#   load_balancer_arn = aws_lb.gitlab_external[0].arn
#   port              = 443
#   protocol          = "TCP"
#   ssl_policy        = var.alb_ssl_policy
#   certificate_arn   = aws_acm_certificate.cert.arn
#   default_action {
#     type             = "forward"
#     target_group_arn = aws_lb_target_group.https_ext_gitlab[0].arn
#   }
# }

##GitLab Rails Ssh
resource "aws_lb_target_group" "ssh_ext_gitlab" {
  count = var.elb_external_create && var.gitlab_rails_node_count > 0 ? 1 : 0
  name     = "${format("%.15s", var.prefix)}-ssh-ext-gitlab"
  port     = 22
  protocol = "TCP"
  #vpc_id   = coalesce(local.vpc_id, local.default_vpc_id)
  vpc_id   = coalesce(var.vpc_id)

  health_check {
    enabled = true
    protocol = "TCP"
    interval            = 10
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_target_group_attachment" "ssh_ext_gitlab_rails" {
  count = var.elb_external_create ? var.gitlab_rails_node_count : 0
  target_group_arn = aws_lb_target_group.ssh_ext_gitlab[0].arn
  target_id        = module.gitlab_rails.instance_ids[count.index]
}

resource "aws_lb_listener" "nlb-listener-ssh" {
  count = var.elb_external_create && var.gitlab_rails_node_count > 0 ? 1 : 0

  load_balancer_arn = aws_lb.gitlab_external[0].arn
  port              = 22
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ssh_ext_gitlab[0].arn
  }
}

output "elb_external" {
  value = {
    "elb_external_host"    = try(aws_lb.gitlab_external[0].dns_name, "")
    "elb_external_zone_id" = try(aws_lb.gitlab_external[0].zone_id, "")
  }
}
