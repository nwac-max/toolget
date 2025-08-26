# Mock the AWS provider to test networking configurations
mock_provider "aws" {
  override_during = plan # https://developer.hashicorp.com/terraform/language/tests/mocking#generated-data

  override_data {
    target = data.aws_availability_zones.defaults
    values = {
      names = ["us-east-1a", "us-east-1b", "us-east-1c"]
    }
  }

  override_resource {
    target = aws_default_vpc.default
    values = {
      id         = "default-vpc"
      cidr_block = "182.31.0.0/16"
    }
  }

  override_resource {
    target = aws_vpc.gitlab_vpc[0]
    values = {
      id         = "get-vpc"
      cidr_block = "172.32.0.0/16"
    }
  }
}

variables {
  default_vpc  = "default-vpc"
  default_cidr = "182.31.0.0/16"

  get_vpc  = "get-vpc"
  get_cidr = "172.32.0.0/16"
}

run "mock_aws_default_network" {
  command = plan

  module {
    source = "../../../gitlab_ref_arch_aws"
  }

  variables {
    prefix                     = "gitlab-test"
    gitlab_rails_node_count    = 1
    gitlab_rails_instance_type = "m5.xlarge"
  }

  assert {
    condition     = output.network.vpc_id == var.default_vpc
    error_message = "Default network should use AWS default VPC ID ${var.default_vpc}, but got ${output.network.vpc_id}"
  }

  assert {
    condition     = output.network.vpc_cidr_block == var.default_cidr
    error_message = "Default network should use AWS default VPC CIDR ${var.default_cidr}, but got ${output.network.vpc_cidr_block}"
  }
}

run "mock_aws_created_network" {
  command = plan

  module {
    source = "../../../gitlab_ref_arch_aws"
  }

  variables {
    prefix = "gitlab-test"

    create_network = true

    vpc_cidr_id    = var.get_vpc
    vpc_cidr_block = var.get_cidr

    gitlab_rails_node_count    = 1
    gitlab_rails_instance_type = "m5.xlarge"
  }

  assert {
    condition     = output.network.vpc_id == var.get_vpc
    error_message = "Created network should use specified VPC ID ${var.get_vpc}, but got ${output.network.vpc_id}"
  }

  assert {
    condition     = output.network.vpc_cidr_block == var.get_cidr
    error_message = "Created network should use specified VPC CIDR ${var.get_cidr}, but got ${output.network.vpc_cidr_block}"
  }
}
