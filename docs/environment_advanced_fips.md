# Advanced - FIPS-enabled GitLab

- [GitLab Environment Toolkit - Quick Start Guide](environment_quick_start_guide.md)
- [GitLab Environment Toolkit - Preparing the environment](environment_prep.md)
- [GitLab Environment Toolkit - Provisioning the environment with Terraform](environment_provision.md)
- [GitLab Environment Toolkit - Configuring the environment with Ansible](environment_configure.md)
- [GitLab Environment Toolkit - Advanced - Custom Config / Tasks / Files, Data Disks, Advanced Search, Container Registry and more](environment_advanced.md)
- [GitLab Environment Toolkit - Advanced - Cloud Native Hybrid](environment_advanced_hybrid.md)
- [GitLab Environment Toolkit - Advanced - Component Cloud Services / Custom (Load Balancers, PostgreSQL, Redis)](environment_advanced_services.md)
- [GitLab Environment Toolkit - Advanced - SSL](environment_advanced_ssl.md)
- [GitLab Environment Toolkit - Advanced - Network Setup](environment_advanced_network.md)
- [**GitLab Environment Toolkit - Advanced - FIPS-compliant / FedRAMP**](environment_advanced_fips.md)
- [GitLab Environment Toolkit - Advanced - Geo](environment_advanced_geo.md)
- [GitLab Environment Toolkit - Advanced - Monitoring](environment_advanced_monitoring.md)
- [GitLab Environment Toolkit - Upgrades (Toolkit, Environment)](environment_upgrades.md)
- [GitLab Environment Toolkit - Considerations After Deployment - Backups, Security](environment_post_considerations.md)
- [GitLab Environment Toolkit - Troubleshooting](environment_troubleshooting.md)

On this page we'll detail provisioning and configuration of a FIPS-enabled GitLab that can be utilized for development and testing. We recommend you only follow this setup if you have a good working knowledge of both the Toolkit and how to setup a [FIPS-enabled GitLab](https://docs.gitlab.com/ee/development/fips_compliance.html).

[[_TOC_]]

## Setup

Deploying a FIPS-enabled GitLab follows the same process as normal GitLab with only minor modifications to the configuration files. [The instructions for setting up a FIPS-enabled Gitlab](https://docs.gitlab.com/ee/development/fips_compliance.html#install-gitlab-with-fips-compliance). The current supported configuration is Cloud Native Hybrid on AWS.

## Amazon Web Services (AWS)

### Omnibus (AWS)

#### Terraform

The Terraform steps for using a [FIPS AMI](https://docs.gitlab.com/ee/development/fips_compliance.html#terraform-use-a-fips-ami), you need to create a `data.tf` with the config provided and make the recommended adjustments to your `environments.tf`.

Create `data.tf` file with FIPS AMI configuration:

```tf
data "aws_ami" "ubuntu_20_04_fips" {
  count = 1

  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu-pro-fips-server/images/hvm-ssd/ubuntu-focal-20.04-amd64-pro-fips-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["aws-marketplace"]
}
```

Update `environment.tf` file with the following:

```tf
module "gitlab_ref_arch_aws" {
  source = "../../modules/gitlab_ref_arch_aws"

  prefix = var.prefix
  ami_id = data.aws_ami.ubuntu_20_04_fips[0].id
  ...
}
```

#### Ansible (AWS)

you will need to apply the [changes to your `vars.yml`](https://docs.gitlab.com/ee/development/fips_compliance.html#ansible-specify-the-fips-omnibus-builds) to use the Omnibus FIPS images.

The `vars.yml` changes are:

```yaml
    # use FIPS version
    gitlab_repo_script_url: "https://packages.gitlab.com/install/repositories/gitlab/gitlab-fips/script.deb.sh"
    gitlab_edition: "gitlab-fips"
```

### Cloud Native - Hybrid

#### Terraform

Follow the steps to [build a custom EKS AMI](https://docs.gitlab.com/ee/development/fips_compliance.html#build-a-custom-eks-ami).

Add the EKS AMI to your `variables.tf`:

```tf
variable "eks_ami_id" {
  default = "ami-0a25e760cd00b027e"
}
```

Create `data.tf` file with FIPS AMI configuration:

```tf
data "aws_ami" "ubuntu_20_04_fips" {
  count = 1

  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu-pro-fips-server/images/hvm-ssd/ubuntu-focal-20.04-amd64-pro-fips-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["aws-marketplace"]
}
```

Update `environment.tf` file with the following:

```tf
module "gitlab_ref_arch_aws" {
  source = "../../modules/gitlab_ref_arch_aws"

  prefix = var.prefix
  ami_id = data.aws_ami.ubuntu_20_04_fips[0].id
  eks_ami_id = var.eks_ami_id
  ...
}
```

#### Ansible

You will need to follow a modified approach following [the guide on using ubi images](https://docs.gitlab.com/ee/development/fips_compliance.html#ansible-use-ubi-images). Instead of creating a new `charts.yml` file and referencing it with `gitlab_charts_custom_config_file`, [sample values](https://gitlab.com/gitlab-org/charts/gitlab/tree/master/examples/fips/values.yaml). To configure GitLab charts to use FIPS images, you need to provide custom Chart values using [Custom Config for Helm](https://gitlab.com/gitlab-org/gitlab-environment-toolkit/-/blob/main/docs/environment_advanced.md#helm).

The minimal `gitlab_charts.yml.j2` that I used:

```yaml
global:
  image:
    pullPolicy: Always  # You can drop this if you're using release tags.
    tagSuffix: -fips


nginx-ingress:
  controller:
    image:
      # NGINX Ingress controller fork:
      #   https://gitlab.com/gitlab-org/cloud-native/charts/gitlab-ingress-nginx:
      repository: registry.gitlab.com/gitlab-org/cloud-native/charts/gitlab-ingress-nginx/controller
      digest: "" #empty to use the tag rather than the digest

```

You can review more [example charts values](https://gitlab.com/gitlab-org/charts/gitlab/tree/master/examples/fips/values.yaml) that might be needed depending on your specific requirements. 
