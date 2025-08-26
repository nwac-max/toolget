# Mock the AWS provider to test without real infrastructure
mock_provider "aws" {}

variables {
  expected_gitlab_rails_nodes = 1
}

run "mock_aws_1k_environment" {
  command = plan

  module {
    source = "../../../gitlab_ref_arch_aws"
  }

  variables {
    prefix = "gitlab-1k-test"

    # 1k Reference Architecture Configuration
    gitlab_rails_node_count    = var.expected_gitlab_rails_nodes
    gitlab_rails_instance_type = "m5.xlarge"
  }

  assert {
    condition     = length(module.gitlab_rails.instance_ids) == var.expected_gitlab_rails_nodes
    error_message = "Should create exactly ${var.expected_gitlab_rails_nodes} GitLab Rails EC2 instance(s), but got ${length(module.gitlab_rails.instance_ids)}"
  }
}
