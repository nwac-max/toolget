# Mock the GCP provider to test without real infrastructure
mock_provider "google" {}

run "mock_gcp_1k_environment" {
  command = plan

  module {
    source = "../../../gitlab_ref_arch_gcp"
  }

  variables {
    prefix                    = "gitlab-1k-test"
    project                   = "test-project-12345"
    service_account_prefix    = "gl1k"
    object_storage_location   = "US-EAST1"
    gitlab_rails_node_count   = 1
    gitlab_rails_machine_type = "n1-standard-8"
  }

  # Reference resources directly (the module is the "root" context in the test)
  assert {
    condition     = length(module.gitlab_rails.machine_names) == 1
    error_message = "Should create exactly 1 GitLab Rails compute instance"
  }

  assert {
    condition     = module.gitlab_rails.machine_types[0] == "n1-standard-8"
    error_message = "GitLab Rails instance should use n1-standard-8 machine type"
  }
}
