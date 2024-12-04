module "gitlab_ref_arch_aws" {
    source = "../../modules/gitlab_ref_arch_aws"

    prefix              = var.prefix
    ssh_public_key      = file(var.ssh_public_key_file)

    # using network mode create with 3 subnets
    create_network = true
    subnet_pub_count = 3

    geo_site       = var.geo_site
    geo_deployment = var.geo_deployment
    rds_geo_tracking_postgres_instance_type= "t3.large"
    rds_geo_tracking_postgres_password = "Gitlabjdp3k"

    # External load balancer node
    haproxy_external_node_count = 1
    haproxy_external_instance_type = "c5.xlarge"

    # External Load Balancer
    haproxy_external_elastic_ip_allocation_ids = [var.external_ip_allocation]

    # Internal Load balancer node
    haproxy_internal_node_count = 1
    haproxy_internal_instance_type = "c5.large"
   
    # Redis
    redis_node_count = 1
    redis_instance_type = "m5.large"
   
    # Postgres
    rds_postgres_instance_type= "t3.large"
    rds_postgres_password="Gitlabjdp3k"
  
    # gitaly
    gitaly_node_count = 3
    gitaly_instance_type = "m5.xlarge"
    
    # praefect
    praefect_node_count = 3
    praefect_instance_type = "c5.large"

    # praefect postgres
    rds_praefect_postgres_instance_type="t3.large"
    rds_praefect_postgres_password="Gitlabjdp3k"

    # nfs
    # gitlab_nfs_node_count = 1
    # gitlab_nfs_instance_type = "c5.xlarge"

    #rails   
    gitlab_rails_node_count = 2
    gitlab_rails_instance_type = "c5.2xlarge"
        
    #sidekiq
    sidekiq_node_count = 1
    sidekiq_instance_type = "m5.xlarge"
}
