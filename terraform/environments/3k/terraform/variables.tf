variable "prefix" {
  default = "gitlab-test-3k"
}

variable "region" {
  default = "us-east-2"
}

variable "ssh_public_key_file" {
  default = "~/.ssh/id_ed25519.pub"
}

variable "external_ip_allocation" {
  default = "eipalloc-03b021f4b486f410f"
}

variable "rds_postgres_password" {}

variable "elasticache_redis_password" {}

variable "rds_praefect_postgres_password" {}