---
stage: GitLab Delivery
group: Operate
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
description: Provision and configure GitLab Geo with multiple secondary replicas.
title: Geo
---

{{< details >}}

- Tier: Premium, Ultimate
- Offering: GitLab Self-Managed

{{< /details >}}

The Toolkit supports the provisioning and configuration of [GitLab Geo](https://about.gitlab.com/solutions/geo/), where multiple secondary environments can be set up as replicas of the primary for more distributed setups.

In these pages we'll detail how to setup Geo. Only follow this setup if you have a good working knowledge of both the Toolkit and Geo. As such, a good starting point before provisioning a Geo deployment, is to follow the [quick start guide](../environment_quick_start_guide.md) and provision a standard GitLab deployment.

## Creating a Geo Deployment

When provisioning a Geo deployment there are a few differences to a single environment that need to be made throughout the process to allow the Toolkit to properly manage the deployment:

- Both environments should share the same admin credentials. For example in the case of GCP the same Service Account.
- The GitLab license is shared between all sites. **The license only needs to be applied to the primary site**.

For the most part, the process is the same as when creating a single environment and as such you should follow the steps for a non Geo deployment starting with [Preparing the environment](../environment_prep.md).

The process to build the environments follows the documentation for [Geo for multiple nodes](https://docs.gitlab.com/ee/administration/geo/replication/multiple_servers.html). The high level steps that will be followed are:

1. [Provision at least 2 environments with Terraform](geo_provision.md)
    - Each environment will share some common labels to identify them as being part of the same Geo deployment
    - Each environment will be identified with a unique site name
1. [Configure the environments with Ansible](geo_configure.md)
    - The Primary site will be able to be logged into prior to Geo being configured.
    - The Secondary site will not be able to be logged into until Geo has been configured.
1. Configure Geo on the Primary and Secondary sites
    - One environment will be identified as being a Primary site and all others will be a Secondary
