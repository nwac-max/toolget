module "gitlab_ref_arch_aws" {
  source = "../../../modules/gitlab_ref_arch_aws"

  ami_id = "ami-0beaa649c482330f7"
  prefix         = var.prefix
  ssh_public_key = file(var.ssh_public_key_file)

  # 10k
  # consul_node_count    = 3
  # consul_instance_type = "c5.large"

  gitaly_node_count    = 3
  gitaly_instance_type = "m5.4xlarge"

  praefect_node_count    = 3
  praefect_instance_type = "c5.large"

  # praefect_postgres_node_count    = 1
  # praefect_postgres_instance_type = "c5.large"

  # gitlab_nfs_node_count    = 1
  # gitlab_nfs_instance_type = "c5.xlarge"

  gitlab_rails_node_count    = 2
  gitlab_rails_instance_type = "c5.9xlarge"

  # haproxy_external_create_node_count         = 1
  # haproxy_external_create_instance_type      = "c5.large"
  # haproxy_external_elastic_ip_allocation_ids = [var.external_ip_allocation]

  elb_internal_create = true
  elb_external_create = true
  alb_internal_create = true
  
  # monitor_node_count    = 1
  # monitor_instance_type = "c5.xlarge"

  # pgbouncer_node_count    = 3
  # pgbouncer_instance_type = "c5.large"

  # postgres_node_count    = 1
  # postgres_instance_type = "m5.2xlarge"

  rds_postgres_instance_type = "m5.2xlarge"
  rds_postgres_password      = var.rds_postgres_password

  rds_praefect_postgres_instance_type = "m5.2xlarge"
  rds_praefect_postgres_password      = var.rds_praefect_postgres_password

  # redis_cache_node_count         = 1
  # redis_cache_instance_type      = "m5.xlarge"
  # redis_persistent_node_count    = 3
  # redis_persistent_instance_type = "m5.xlarge"
  elasticache_redis_password                 = var.elasticache_redis_password
  elasticache_redis_cache_node_count         = 2
  elasticache_redis_cache_instance_type      = "m5.xlarge"
  elasticache_redis_persistent_node_count    = 2
  elasticache_redis_persistent_instance_type = "m5.xlarge"

  # sidekiq_node_count    = 4
  # sidekiq_instance_type = "m5.xlarge"
}

output "gitlab_ref_arch_aws" {
  value = module.gitlab_ref_arch_aws
}
