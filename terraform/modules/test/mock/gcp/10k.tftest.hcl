# Mock the GCP provider to test without real infrastructure
mock_provider "google" {}

run "mock_gcp_10k_environment" {
  command = plan

  module {
    source = "../../../gitlab_ref_arch_gcp"
  }

  variables {
    prefix                 = "gitlab-10k-test"
    project                = "test-project-12345"
    service_account_prefix = "gl10k"

    create_network = true

    # 10k Reference Architecture Configuration
    consul_node_count   = 3
    consul_machine_type = "n1-highcpu-2"

    gitaly_node_count   = 3
    gitaly_machine_type = "n1-standard-16"

    praefect_node_count   = 3
    praefect_machine_type = "n1-highcpu-2"

    praefect_postgres_node_count   = 1
    praefect_postgres_machine_type = "n1-highcpu-2"

    gitlab_rails_node_count   = 3
    gitlab_rails_machine_type = "n1-highcpu-32"

    haproxy_external_node_count   = 1
    haproxy_external_machine_type = "n1-highcpu-4"
    haproxy_internal_node_count   = 1
    haproxy_internal_machine_type = "n1-highcpu-4"

    monitor_node_count   = 1
    monitor_machine_type = "n1-highcpu-4"

    opensearch_vm_node_count   = 3
    opensearch_vm_machine_type = "n1-highcpu-16"
    opensearch_vm_disk_type    = "pd-balanced"
    opensearch_vm_disk_size    = "100"

    pgbouncer_node_count   = 3
    pgbouncer_machine_type = "n1-highcpu-2"

    postgres_node_count   = 3
    postgres_machine_type = "n1-standard-8"

    redis_cache_node_count         = 3
    redis_cache_machine_type       = "n1-standard-4"
    redis_persistent_node_count    = 3
    redis_persistent_machine_type  = "n1-standard-4"

    sidekiq_node_count   = 4
    sidekiq_machine_type = "n1-standard-4"
  }

  # Assert Consul cluster configuration (distributed configuration management)
  assert {
    condition     = length(module.consul.machine_names) == 3
    error_message = "10k architecture should create exactly 3 Consul nodes for HA"
  }

  assert {
    condition     = module.consul.machine_types[0] == "n1-highcpu-2"
    error_message = "Consul nodes should use n1-highcpu-2 for 10k architecture"
  }

  # Assert Gitaly cluster configuration (Git repository storage)
  assert {
    condition     = length(module.gitaly.machine_names) == 3
    error_message = "10k architecture should create exactly 3 Gitaly nodes for HA"
  }

  assert {
    condition     = module.gitaly.machine_types[0] == "n1-standard-16"
    error_message = "Gitaly nodes should use n1-standard-16 for 10k workload (high memory for Git operations)"
  }

  # Assert Praefect cluster configuration (Gitaly load balancer/proxy)
  assert {
    condition     = length(module.praefect.machine_names) == 3
    error_message = "10k architecture should create exactly 3 Praefect nodes for HA"
  }

  assert {
    condition     = module.praefect.machine_types[0] == "n1-highcpu-2"
    error_message = "Praefect nodes should use n1-highcpu-2 for proxy workload"
  }

  # Assert Praefect PostgreSQL configuration
  assert {
    condition     = length(module.praefect_postgres.machine_names) == 1
    error_message = "10k architecture should create 1 Praefect PostgreSQL node"
  }

  assert {
    condition     = module.praefect_postgres.machine_types[0] == "n1-highcpu-2"
    error_message = "Praefect PostgreSQL should use n1-highcpu-2"
  }

  # Assert GitLab Rails cluster configuration (main application servers)
  assert {
    condition     = length(module.gitlab_rails.machine_names) == 3
    error_message = "10k architecture should create exactly 3 GitLab Rails nodes for HA"
  }

  assert {
    condition     = module.gitlab_rails.machine_types[0] == "n1-highcpu-32"
    error_message = "GitLab Rails nodes should use n1-highcpu-32 for 10k user load (high CPU for web requests)"
  }

  # Assert HAProxy load balancer configuration
  assert {
    condition     = length(module.haproxy_external.machine_names) == 1
    error_message = "10k architecture should create 1 external HAProxy node"
  }

  assert {
    condition     = module.haproxy_external.machine_types[0] == "n1-highcpu-4"
    error_message = "External HAProxy should use n1-highcpu-4 for load balancing"
  }

  assert {
    condition     = length(module.haproxy_internal.machine_names) == 1
    error_message = "10k architecture should create 1 internal HAProxy node"
  }

  assert {
    condition     = module.haproxy_internal.machine_types[0] == "n1-highcpu-4"
    error_message = "Internal HAProxy should use n1-highcpu-4 for internal load balancing"
  }

  # Assert monitoring configuration
  assert {
    condition     = length(module.monitor.machine_names) == 1
    error_message = "10k architecture should create 1 monitoring node"
  }

  assert {
    condition     = module.monitor.machine_types[0] == "n1-highcpu-4"
    error_message = "Monitor node should use n1-highcpu-4"
  }

  # Assert OpenSearch cluster configuration (search and logging)
  assert {
    condition     = length(module.opensearch_vm.machine_names) == 3
    error_message = "10k architecture should create exactly 3 OpenSearch nodes for HA"
  }

  assert {
    condition     = module.opensearch_vm.machine_types[0] == "n1-highcpu-16"
    error_message = "OpenSearch nodes should use n1-highcpu-16 for search workload"
  }

  # Assert PgBouncer cluster configuration (PostgreSQL connection pooling)
  assert {
    condition     = length(module.pgbouncer.machine_names) == 3
    error_message = "10k architecture should create exactly 3 PgBouncer nodes for HA"
  }

  assert {
    condition     = module.pgbouncer.machine_types[0] == "n1-highcpu-2"
    error_message = "PgBouncer nodes should use n1-highcpu-2 for connection pooling"
  }

  # Assert PostgreSQL cluster configuration (main database)
  assert {
    condition     = length(module.postgres.machine_names) == 3
    error_message = "10k architecture should create exactly 3 PostgreSQL nodes for HA"
  }

  assert {
    condition     = module.postgres.machine_types[0] == "n1-standard-8"
    error_message = "PostgreSQL nodes should use n1-standard-8 for database workload (balanced CPU/memory)"
  }

  # Assert Redis Cache cluster configuration
  assert {
    condition     = length(module.redis_cache.machine_names) == 3
    error_message = "10k architecture should create exactly 3 Redis cache nodes for HA"
  }

  assert {
    condition     = module.redis_cache.machine_types[0] == "n1-standard-4"
    error_message = "Redis cache nodes should use n1-standard-4"
  }

  # Assert Redis Persistent cluster configuration
  assert {
    condition     = length(module.redis_persistent.machine_names) == 3
    error_message = "10k architecture should create exactly 3 Redis persistent nodes for HA"
  }

  assert {
    condition     = module.redis_persistent.machine_types[0] == "n1-standard-4"
    error_message = "Redis persistent nodes should use n1-standard-4"
  }

  # Assert Sidekiq cluster configuration (background job processing)
  assert {
    condition     = length(module.sidekiq.machine_names) == 4
    error_message = "10k architecture should create exactly 4 Sidekiq nodes for job processing capacity"
  }

  assert {
    condition     = module.sidekiq.machine_types[0] == "n1-standard-4"
    error_message = "Sidekiq nodes should use n1-standard-4 for background job processing"
  }

  # Assert total architecture complexity (all components present)
  assert {
    condition = (
      length(module.consul.machine_names) +
      length(module.gitaly.machine_names) +
      length(module.praefect.machine_names) +
      length(module.gitlab_rails.machine_names) +
      length(module.sidekiq.machine_names) +
      length(module.postgres.machine_names) +
      length(module.redis_cache.machine_names) +
      length(module.redis_persistent.machine_names) +
      length(module.pgbouncer.machine_names) +
      length(module.opensearch_vm.machine_names) +
      length(module.haproxy_external.machine_names) +
      length(module.haproxy_internal.machine_names) +
      length(module.monitor.machine_names) +
      length(module.praefect_postgres.machine_names)
    ) == 35
    error_message = "10k architecture should create exactly 35 total nodes across all services"
  }
}
