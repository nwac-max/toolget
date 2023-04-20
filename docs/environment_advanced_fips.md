# Advanced - FIPS-compliant / FedRAMP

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
- [GitLab Environment Toolkit - Legacy Setups](environment_legacy.md)
- [GitLab Environment Toolkit - Considerations After Deployment - Backups, Security](environment_post_considerations.md)
- [GitLab Environment Toolkit - Troubleshooting](environment_troubleshooting.md)


On this page we'll detail provisioning and configuration of [FIPS-compliant GitLab](https://docs.gitlab.com/ee/development/fips_compliance.html). We recommend you only do follow this setup if you have a good working knowledge of both the Toolkit.

[[_TOC_]]

## Setup

Deploying FIPS-compliant GitLab follows the same process as normal GitLab with only minor modifications to the configuration files. The instructions for setting up FIPS-compatible Gitlab are [here](https://docs.gitlab.com/ee/development/fips_compliance.html#install-gitlab-with-fips-compliance).

### Terraform

The Terraform steps are [here](https://docs.gitlab.com/ee/development/fips_compliance.html#terraform-use-a-fips-ami), you need to create a `data.tf` with the config provided and make the recommended adjustments to your `environments.tf`.

### Ansible

If you are doing an Omnibus or Cloud Native - Hybrid installation, you will need to apply the changes to your `vars.yml` specified [here](https://docs.gitlab.com/ee/development/fips_compliance.html#ansible-specify-the-fips-omnibus-builds) to use the Omnibus FIPS images.

If you are doing a Cloud Native or Cloud Native - Hybrid installation, you will need to follow a modified approach following the definion [here](https://docs.gitlab.com/ee/development/fips_compliance.html#ansible-use-ubi-images). Instead of creating a new `charts.yml` file and referencing it with `gitlab_charts_custom_config_file`. Sample values are given [here](https://gitlab.com/gitlab-org/charts/gitlab/tree/master/examples/fips/values.yaml?_gl=1*ou201l*_ga*MTY5OTc1NTk4LjE2NjYzNjgxMTQ.*_ga_ENFH3X7M5Y*MTY4MTk0ODMzMS4yOC4wLjE2ODE5NDgzMzEuMC4wLjA.). You put the contents of the `charts.yml` file into a `gitlab_charts.yml.j2` file as specified [here](https://gitlab.com/gitlab-org/gitlab-environment-toolkit/-/blob/main/docs/environment_advanced.md#helm).

The minimal `gitlab_charts.yml.j2` that worked was:

```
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

Please review the [sample](https://gitlab.com/gitlab-org/charts/gitlab/tree/master/examples/fips/values.yaml?_gl=1*ou201l*_ga*MTY5OTc1NTk4LjE2NjYzNjgxMTQ.*_ga_ENFH3X7M5Y*MTY4MTk0ODMzMS4yOC4wLjE2ODE5NDgzMzEuMC4wLjA.) for other configuration values you may need for your specific instance.