# Mock the AWS provider to test without real infrastructure
mock_provider "aws" {}

run "mock_aws_1k_environment" {
  command = plan

  module {
    source = "../../../gitlab_ref_arch_aws"
  }

  variables {
    prefix = "gitlab-1k-test"

    # 1k Reference Architecture Configuration
    gitlab_rails_node_count    = 1
    gitlab_rails_instance_type = "m5.xlarge"
  }

  assert {
    condition     = length(module.gitlab_rails.instance_ids) == 1
    error_message = "Should create exactly 1 GitLab Rails EC2 instance"
  }
}
