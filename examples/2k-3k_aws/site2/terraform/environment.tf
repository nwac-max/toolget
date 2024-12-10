module "gitlab_ref_arch_aws" {
    source = "../../../modules/gitlab_ref_arch_aws"

    prefix              = var.prefix
    ssh_public_key      = file(var.ssh_public_key_file)

    # using network mode create with 1 subnets
    create_network = true
    subnet_pub_count = 2

    geo_site       = var.geo_site
    geo_deployment = var.geo_deployment

    # External load balancer node
    haproxy_external_node_count = 1
    haproxy_external_instance_type = "c5.xlarge"
    haproxy_external_elastic_ip_allocation_ids = [var.external_ip_allocation]

    #rails   
    gitlab_rails_node_count = 1
    gitlab_rails_instance_type = "c5.2xlarge"

    # RDS Postgres - Gitlab DB read replica
    #rds_postgres_read_replica_count = 1

    # Postgres
    rds_postgres_instance_type= "t3.large"
    rds_postgres_password="Gitlabjdp3k"
    rds_postgres_read_replica_count = 1
    rds_postgres_backup_retention_period = 1

    #rds/postgres/geo tracking
    rds_geo_tracking_postgres_instance_type = "t3.large"
    rds_geo_tracking_postgres_password = "Gitlabjdp3k"
    rds_geo_tracking_postgres_backup_retention_period = 1

    # RDS/Postgres - Geo Tracking read replica
    #rds_geo_tracking_postgres_read_replica_count = 1    
}

output "gitlab_ref_arch_aws" {
  value = module.gitlab_ref_arch_aws
}

