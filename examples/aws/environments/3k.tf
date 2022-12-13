module "gitlab_ref_arch_aws" {
  source = "../../modules/gitlab_ref_arch_aws"

  prefix         = var.prefix
  ssh_public_key = file(var.ssh_public_key_file)

  consul_node_count    = 3
  consul_instance_type = "c5.large"

  gitaly_node_count    = 3
  gitaly_instance_type = "m5.xlarge"

  praefect_node_count    = 3
  praefect_instance_type = "c5.large"

  praefect_postgres_node_count    = 1
  praefect_postgres_instance_type = "c5.large"

  gitlab_nfs_node_count    = 1
  gitlab_nfs_instance_type = "c5.xlarge"

  gitlab_rails_node_count    = 3
  gitlab_rails_instance_type = "c5.2xlarge"

  haproxy_external_node_count                = 1
  haproxy_external_instance_type             = "c5.large"
  haproxy_external_elastic_ip_allocation_ids = [var.external_ip_allocation]
  haproxy_internal_node_count                = 1
  haproxy_internal_instance_type             = "c5.large"

  monitor_node_count    = 1
  monitor_instance_type = "c5.large"

  pgbouncer_node_count    = 3
  pgbouncer_instance_type = "c5.large"

  postgres_node_count    = 3
  postgres_instance_type = "m5.large"

  redis_node_count    = 3
  redis_instance_type = "m5.large"

  sidekiq_node_count    = 4
  sidekiq_instance_type = "m5.large"
}

output "gitlab_ref_arch_aws" {
  value = module.gitlab_ref_arch_aws
}
