# Mock the AWS provider to test without real infrastructure
mock_provider "aws" {}

run "mock_aws_10k_environment" {
  command = plan

  module {
    source = "../../../gitlab_ref_arch_aws"
  }

  variables {
    prefix = "gitlab-10k-test"

    # 10k Reference Architecture Configuration
    consul_node_count    = 3
    consul_instance_type = "c5.large"

    gitaly_node_count    = 3
    gitaly_instance_type = "m5.4xlarge"

    praefect_node_count    = 3
    praefect_instance_type = "c5.large"

    praefect_postgres_node_count    = 1
    praefect_postgres_instance_type = "c5.large"

    gitlab_rails_node_count    = 3
    gitlab_rails_instance_type = "c5.9xlarge"

    haproxy_external_node_count    = 1
    haproxy_external_instance_type = "c5.xlarge"
    haproxy_internal_node_count    = 1
    haproxy_internal_instance_type = "c5.xlarge"

    monitor_node_count    = 1
    monitor_instance_type = "c5.xlarge"

    opensearch_vm_node_count    = 3
    opensearch_vm_instance_type = "m5.4xlarge"
    opensearch_vm_disk_type     = "gp3"
    opensearch_vm_disk_size     = "100"

    pgbouncer_node_count    = 3
    pgbouncer_instance_type = "c5.large"

    postgres_node_count    = 3
    postgres_instance_type = "m5.2xlarge"

    redis_cache_node_count         = 3
    redis_cache_instance_type      = "m5.xlarge"
    redis_persistent_node_count    = 3
    redis_persistent_instance_type = "m5.xlarge"

    sidekiq_node_count    = 4
    sidekiq_instance_type = "m5.xlarge"
  }

  # Assert Consul cluster configuration (distributed configuration management)
  assert {
    condition     = length(module.consul.instance_ids) == 3
    error_message = "10k architecture should create exactly 3 Consul nodes for HA"
  }

  # Assert Gitaly cluster configuration (Git repository storage)
  assert {
    condition     = length(module.gitaly.instance_ids) == 3
    error_message = "10k architecture should create exactly 3 Gitaly nodes for HA"
  }

  # Assert Praefect cluster configuration (Gitaly load balancer/proxy)
  assert {
    condition     = length(module.praefect.instance_ids) == 3
    error_message = "10k architecture should create exactly 3 Praefect nodes for HA"
  }

  # Assert Praefect PostgreSQL configuration
  assert {
    condition     = length(module.praefect_postgres.instance_ids) == 1
    error_message = "10k architecture should create 1 Praefect PostgreSQL node"
  }

  # Assert GitLab Rails cluster configuration (main application servers)
  assert {
    condition     = length(module.gitlab_rails.instance_ids) == 3
    error_message = "10k architecture should create exactly 3 GitLab Rails nodes for HA"
  }

  # Assert HAProxy load balancer configuration
  assert {
    condition     = length(module.haproxy_external.instance_ids) == 1
    error_message = "10k architecture should create 1 external HAProxy node"
  }

  assert {
    condition     = length(module.haproxy_internal.instance_ids) == 1
    error_message = "10k architecture should create 1 internal HAProxy node"
  }

  # Assert monitoring configuration
  assert {
    condition     = length(module.monitor.instance_ids) == 1
    error_message = "10k architecture should create 1 monitoring node"
  }

  # Assert OpenSearch cluster configuration (search and logging)
  assert {
    condition     = length(module.opensearch_vm.instance_ids) == 3
    error_message = "10k architecture should create exactly 3 OpenSearch nodes for HA"
  }

  # Assert PgBouncer cluster configuration (PostgreSQL connection pooling)
  assert {
    condition     = length(module.pgbouncer.instance_ids) == 3
    error_message = "10k architecture should create exactly 3 PgBouncer nodes for HA"
  }

  # Assert PostgreSQL cluster configuration (main database)
  assert {
    condition     = length(module.postgres.instance_ids) == 3
    error_message = "10k architecture should create exactly 3 PostgreSQL nodes for HA"
  }

  # Assert Redis Cache cluster configuration
  assert {
    condition     = length(module.redis_cache.instance_ids) == 3
    error_message = "10k architecture should create exactly 3 Redis cache nodes for HA"
  }

  # Assert Redis Persistent cluster configuration
  assert {
    condition     = length(module.redis_persistent.instance_ids) == 3
    error_message = "10k architecture should create exactly 3 Redis persistent nodes for HA"
  }

  # Assert Sidekiq cluster configuration (background job processing)
  assert {
    condition     = length(module.sidekiq.instance_ids) == 4
    error_message = "10k architecture should create exactly 4 Sidekiq nodes for job processing capacity"
  }

  # Assert total architecture complexity (all components present)
  assert {
    condition = (
      length(module.consul.instance_ids) +
      length(module.gitaly.instance_ids) +
      length(module.praefect.instance_ids) +
      length(module.gitlab_rails.instance_ids) +
      length(module.sidekiq.instance_ids) +
      length(module.postgres.instance_ids) +
      length(module.redis_cache.instance_ids) +
      length(module.redis_persistent.instance_ids) +
      length(module.pgbouncer.instance_ids) +
      length(module.opensearch_vm.instance_ids) +
      length(module.haproxy_external.instance_ids) +
      length(module.haproxy_internal.instance_ids) +
      length(module.monitor.instance_ids) +
      length(module.praefect_postgres.instance_ids)
    ) == 35
    error_message = "10k architecture should create exactly 35 total nodes across all services"
  }
}
