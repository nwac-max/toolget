
mock_provider "azurerm" {}

run "mock_azure_1k_environment" {
  command = plan

  module {
    source = "../../../gitlab_ref_arch_azure"
  }

  variables {
    prefix               = "gitlab-10k-test"
    storage_account_name = "gitlab10ktest"
    resource_group_name  = "gitlab-10k-test"
    vm_admin_username    = "gitlab"
    ssh_public_key       = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHixxgIecuJvikK/QZt0ZfI1EYdaXtfgDfm0Fdwx94tt test@example.com"

    consul_node_count = 3
    consul_size       = "Standard_F2s_v2"

    gitaly_node_count = 3
    gitaly_size       = "Standard_D16s_v3"

    praefect_node_count = 3
    praefect_size       = "Standard_F2s_v2"

    praefect_postgres_node_count = 1
    praefect_postgres_size       = "Standard_F2s_v2"

    gitlab_rails_node_count = 3
    gitlab_rails_size       = "Standard_F32s_v2"

    haproxy_external_node_count = 1
    haproxy_external_size       = "Standard_F4s_v2"

    haproxy_internal_node_count = 1
    haproxy_internal_size       = "Standard_F4s_v2"

    monitor_node_count = 1
    monitor_size       = "Standard_F4s_v2"

    opensearch_vm_node_count = 3
    opensearch_vm_size       = "Standard_F4s_v2"

    pgbouncer_node_count = 3
    pgbouncer_size       = "Standard_F2s_v2"

    postgres_node_count = 3
    postgres_size       = "Standard_D8s_v3"

    redis_cache_node_count      = 3
    redis_cache_size            = "Standard_D4s_v3"
    redis_persistent_node_count = 3
    redis_persistent_size       = "Standard_D4s_v3"

    sidekiq_node_count = 4
    sidekiq_size       = "Standard_D4s_v3"
  }

  assert {
    condition     = length(module.consul.virtual_machine_ids) == 3
    error_message = "10k architecture should create exactly 3 Consul nodes for HA"
  }

  # Assert Gitaly cluster configuration (Git repository storage)
  assert {
    condition     = length(module.gitaly.virtual_machine_ids) == 3
    error_message = "10k architecture should create exactly 3 Gitaly nodes for HA"
  }

  # Assert Praefect cluster configuration (Gitaly load balancer/proxy)
  assert {
    condition     = length(module.praefect.virtual_machine_ids) == 3
    error_message = "10k architecture should create exactly 3 Praefect nodes for HA"
  }

  # Assert Praefect PostgreSQL configuration
  assert {
    condition     = length(module.praefect_postgres.virtual_machine_ids) == 1
    error_message = "10k architecture should create 1 Praefect PostgreSQL node"
  }

  # Assert GitLab Rails cluster configuration (main application servers)
  assert {
    condition     = length(module.gitlab_rails.virtual_machine_ids) == 3
    error_message = "10k architecture should create exactly 3 GitLab Rails nodes for HA"
  }

  # Assert HAProxy load balancer configuration
  assert {
    condition     = length(module.haproxy_external.virtual_machine_ids) == 1
    error_message = "10k architecture should create 1 external HAProxy node"
  }

  assert {
    condition     = length(module.haproxy_internal.virtual_machine_ids) == 1
    error_message = "10k architecture should create 1 internal HAProxy node"
  }

  # Assert monitoring configuration
  assert {
    condition     = length(module.monitor.virtual_machine_ids) == 1
    error_message = "10k architecture should create 1 monitoring node"
  }

  # Assert OpenSearch cluster configuration (search and logging)
  assert {
    condition     = length(module.opensearch_vm.virtual_machine_ids) == 3
    error_message = "10k architecture should create exactly 3 OpenSearch nodes for HA"
  }

  # Assert PgBouncer cluster configuration (PostgreSQL connection pooling)
  assert {
    condition     = length(module.pgbouncer.virtual_machine_ids) == 3
    error_message = "10k architecture should create exactly 3 PgBouncer nodes for HA"
  }

  # Assert PostgreSQL cluster configuration (main database)
  assert {
    condition     = length(module.postgres.virtual_machine_ids) == 3
    error_message = "10k architecture should create exactly 3 PostgreSQL nodes for HA"
  }

  # Assert Redis Cache cluster configuration
  assert {
    condition     = length(module.redis_cache.virtual_machine_ids) == 3
    error_message = "10k architecture should create exactly 3 Redis cache nodes for HA"
  }

  # Assert Redis Persistent cluster configuration
  assert {
    condition     = length(module.redis_persistent.virtual_machine_ids) == 3
    error_message = "10k architecture should create exactly 3 Redis persistent nodes for HA"
  }

  # Assert Sidekiq cluster configuration (background job processing)
  assert {
    condition     = length(module.sidekiq.virtual_machine_ids) == 4
    error_message = "10k architecture should create exactly 4 Sidekiq nodes for job processing capacity"
  }

  # Assert total architecture complexity (all components present)
  assert {
    condition = (
      length(module.consul.virtual_machine_ids) +
      length(module.gitaly.virtual_machine_ids) +
      length(module.praefect.virtual_machine_ids) +
      length(module.gitlab_rails.virtual_machine_ids) +
      length(module.sidekiq.virtual_machine_ids) +
      length(module.postgres.virtual_machine_ids) +
      length(module.redis_cache.virtual_machine_ids) +
      length(module.redis_persistent.virtual_machine_ids) +
      length(module.pgbouncer.virtual_machine_ids) +
      length(module.opensearch_vm.virtual_machine_ids) +
      length(module.haproxy_external.virtual_machine_ids) +
      length(module.haproxy_internal.virtual_machine_ids) +
      length(module.monitor.virtual_machine_ids) +
      length(module.praefect_postgres.virtual_machine_ids)
    ) == 35
    error_message = "10k architecture should create exactly 35 total nodes across all services"
  }
}
