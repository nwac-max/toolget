resource "aws_ebs_volume" "gitlab_monitor" {
  availability_zone = var.azs
  type              = "gp2"
  encrypted         = true
  size              = var.git_size
  tags = {
  gitlab_snapshot = "true"
  Name = "monitor" }
}

