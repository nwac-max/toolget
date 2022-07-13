terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      # TODO: Remove after upgrading to GET release 3.2.x or newer.
      # This is a temporary workaround and will be removed once the
      # following issue is resolved:
      #   https://gitlab.com/gitlab-com/gl-infra/gitlab-dedicated/team/-/issues/819
      version = "~> 4.9"
    }
  }
}
