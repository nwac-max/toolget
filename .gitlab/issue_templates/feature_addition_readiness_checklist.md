<!-- Template for Adding New Features/Components to GitLab Environment Toolkit -->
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
- [ ] Changes are compatible with advanced GET with Component Cloud Services configurations:
  - [ ] Load Balancers (Internal, External)
  - [ ] PostgreSQL (RDS, CloudSQL)
  - [ ] Redis (ElastiCache, Memorystore)

#### Deployment and Migration

- [ ] Migration plan from existing GET installations
- [ ] Expected changes to Toolkit upgrade process
- [ ] Expected changes to GitLab upgrades process (ZDU / downtime)
- [ ] Expected changes to downgrade process
- [ ] Uninstall process documented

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
- [ ] Identity, Access, and Secret Management:
  - [ ] New forms of Authentication documented (if any)
  - [ ] Service accounts follow the least privilege principle

#### Geo Compatibility

- [ ] Compatible with Geo setup in supported cloud providers (AWS, GCP)
- [ ] Geo-specific processes (Install, Upgrade, Failover, Recovery, Replication)

#### Database

- [ ] Compatible with existing Database setups:
  - [ ] GitLab Database
  - [ ] Praefect Database
  - [ ] Geo Tracking Database
- [ ] Required database extensions
- [ ] Database load balancing support

#### High Availability and Scaling

- [ ] Supports multi-zone deployment
- [ ] Supports multi-region deployment
- [ ] Scaling capabilities - Horizontal / Vertical

#### Monitoring and Maintenance

- [ ] Monitoring setup documented:
  - [ ] Omnibus (Monitoring node with Prometheus and custom scraping)
  - [ ] Hybrid (custom monitoring setup with `kube-prometheus-stack`)
- [ ] Expected changes to Toolkit upgrade process
- [ ] Expected changes to GitLab upgrades process (ZDU / downtime)
- [ ] Expected changes to downgrade process
- [ ] Support for existing Backup object storage
- [ ] Uninstall process documented
