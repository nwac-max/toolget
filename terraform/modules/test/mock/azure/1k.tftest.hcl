
mock_provider "azurerm" {}

run "mock_azure_1k_environment" {
  command = plan

  module {
    source = "../../../gitlab_ref_arch_azure"
  }

  variables {
    prefix               = "gitlab-1k-test"
    storage_account_name = "gitlab1ktest"
    resource_group_name  = "gitlab-1k-test"
    vm_admin_username    = "gitlab"
    ssh_public_key       = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHixxgIecuJvikK/QZt0ZfI1EYdaXtfgDfm0Fdwx94tt test@example.com"

    # 1k Reference Architecture Configuration
    gitlab_rails_node_count = 1
    gitlab_rails_size       = "Standard_F32s_v2"
  }

  assert {
    condition     = length(module.gitlab_rails.virtual_machine_ids) == 1
    error_message = "Should create exactly 1 GitLab Rails EC2 instance"
  }
}
