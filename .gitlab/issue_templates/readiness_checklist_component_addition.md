<!-- Template for adding new components to GitLab Environment Toolkit

This template guides the process of adding new components to the GitLab Environment Toolkit (GET). It ensures that proposed additions meet GET's technical design standards and self-managed component maturity requirements.
-->
---

## Instructions

1. Replace the placeholder text in each section with relevant information about your proposed component.
1. Check off items in the checklists as you complete them.
1. Provide links to any relevant documentation or reviews where requested.
1. If an item is not applicable, explain why in a comment below the item.

## Author's checklist

- [ ] [Feature Overview](#feature-overview) section filled out.
- [ ] [Operational Readiness and Compatibility](#operational-readiness-and-compatibility) section filled out.
- [ ] [Toolkit readiness](#toolkit-readiness) section filled out.
- [ ] Set the ~"workflow::ready for review" label when all required details are given.

---

### Feature Overview

- [ ] Brief description of the feature/component and its purpose
- [ ] Justification for adding it to GET

### Operational Readiness and Compatibility

- [ ] Link to completed [Operational readiness](https://gitlab.com/gitlab-org/gitlab/-/blob/master/.gitlab/issue_templates/Operational%20Readiness.md?ref_type=heads) review
- [ ] Link to completed [Reference Architecture](https://gitlab.com/gitlab-org/quality/reference-architectures/-/blob/main/.gitlab/issue_templates/new-component.md?ref_type=heads) review

### Toolkit readiness

Below checklist provides opinionated list of items for Toolkit readiness.

#### Compatibility

- [ ] Minimum supported GitLab version
- [ ] Compatible with GET supported OSes and existing dependencies
- [ ] Component can be provisioned with Terraform (if applicable)
- [ ] Supported in all supported cloud providers (GCP, AWS, Azure)
- [ ] Considerations for on-premises deployments
- [ ] Compatible with advanced GET configurations:
  - [ ] Custom Config/Tasks/Files
  - [ ] Gitaly Sharded/Cluster
  - [ ] Advanced Search (OpenSearch, Elasticsearch)
  - [ ] Container Registry
  - [ ] GitLab Pages
- [ ] Compatible with advanced GET with Component Cloud Services configurations:
  - [ ] Load Balancers (Internal, External)
  - [ ] PostgreSQL (RDS, CloudSQL)
  - [ ] Redis (ElastiCache, Memorystore)

#### Geo Compatibility

- [ ] Compatible with Geo setup in supported cloud providers (AWS, GCP)
- [ ] Geo-specific processes
  - [ ] Install
  - [ ] Upgrade
  - [ ] Failover and Recovery
  - [ ] Replication (container registry, database)
  - [ ] Migrating from an external Primary Site using Geo
  - [ ] Multiple Geo Secondary Sites

#### Deployment and Migration

- [ ] Migration plan from existing GET installations
- [ ] Expected changes to Toolkit upgrade process
- [ ] Expected changes to GitLab upgrades process (zero downtime / with downtime)
- [ ] Expected changes to downgrade process
- [ ] Support for existing Backup object storage
- [ ] Uninstall process supported

#### Networking and Security

- [ ] Network configurations supported:
  - [ ] Default
  - [ ] Created
  - [ ] Existing
- [ ] Expected changes to inbound and outbound traffic in each provider:
  - [ ] AWS - Security Groups
  - [ ] GCP - Firewall Rules
  - [ ] Azure - Network Security Groups
- [ ] Disabled external IP / Offline mode supported
- [ ] SSL configurations:
  - [ ] Supports external SSL termination (Let's Encrypt / User provided certs)
  - [ ] Requires internal SSL configuration (Rails, Pages, Registry, other components)
- [ ] Security considerations:
  - [ ] Supports IRSA (AWS) / Workload Identity (GCP)
  - [ ] Compatible with Customer-Managed Encryption Keys (CMEK)
- [ ] Expected changes to Identity, Access, and Secret Management

#### High Availability and Scaling

- [ ] Supports multi-zone deployment
- [ ] Supports multi-region deployment
- [ ] Scaling capabilities - Horizontal / Vertical

#### Monitoring

- [ ] Monitoring setup support:
  - [ ] Omnibus (Monitoring node with Prometheus and custom scraping)
  - [ ] Hybrid (custom monitoring setup with `kube-prometheus-stack`)
