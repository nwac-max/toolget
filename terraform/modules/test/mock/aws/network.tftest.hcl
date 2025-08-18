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
      id         = "vpc-12345default"
      cidr_block = "182.31.0.0/16"
    }
  }
}

# Default Network (baseline)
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
    condition     = output.network.vpc_id == "vpc-12345default"
    error_message = "Default network should use AWS default VPC ID"
  }

  assert {
    condition     = output.network.vpc_cidr_block == "182.31.0.0/16"
    error_message = "Default network should use AWS default VPC CIDR"
  }
}

# Created Network
run "mock_aws_created_network" {
  command = plan

  module {
    source = "../../../gitlab_ref_arch_aws"
  }

  variables {
    prefix         = "gitlab-test"
    create_network = true

    gitlab_rails_node_count    = 1
    gitlab_rails_instance_type = "m5.xlarge"
  }

  # Created network should use custom CIDR
  assert {
    condition     = output.network.vpc_cidr_block == "172.31.0.0/16"
    error_message = "Created network should use custom CIDR when specified"
  }

  # Created network should have route tables (vs empty in default)
  assert {
    condition     = length(output.network.vpc_route_table_pub_ids) > 0
    error_message = "Created network should create public route tables"
  }
}

# Existing Network
run "mock_aws_existing_network" {
  command = plan

  module {
    source = "../../../gitlab_ref_arch_aws"
  }

  variables {
    prefix                     = "gitlab-test"
    vpc_id                     = "vpc-12345678"
    subnet_pub_ids             = ["subnet-12345678", "subnet-87654321"]
    gitlab_rails_node_count    = 1
    gitlab_rails_instance_type = "m5.xlarge"
  }

  # Should use exact existing resources
  assert {
    condition     = output.network.vpc_id == "vpc-12345678"
    error_message = "Existing network should use specified VPC"
  }

  assert {
    condition     = contains(output.network.vpc_subnet_pub_ids, "subnet-12345678")
    error_message = "Existing network should use specified subnet IDs exactly"
  }
}

# Private Subnets Configuration
run "test_network_modes_are_mutually_exclusive" {
  command = plan

  module {
    source = "../../../gitlab_ref_arch_aws"
  }

  variables {
    prefix                     = "gitlab-test"
    # Try to set conflicting network modes
    create_network             = true
    vpc_id                     = "vpc-existing123"
    subnet_pub_ids             = ["subnet-existing123", "subnet-existing456", "subnet-existing789"]
    gitlab_rails_node_count    = 1
    gitlab_rails_instance_type = "m5.xlarge"
  }

  # Should use existing network when both are set (existing takes precedence)
  assert {
    condition     = output.network.vpc_id == "vpc-existing123"
    error_message = "Existing network should take precedence over create_network when both are specified"
  }
}
