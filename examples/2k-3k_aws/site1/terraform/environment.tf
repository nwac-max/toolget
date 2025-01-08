module "gitlab_ref_arch_aws" {
    source = "../../../modules/gitlab_ref_arch_aws"

    prefix              = var.prefix
    ssh_public_key      = file(var.ssh_public_key_file)

    # using network mode create with 2 subnets
    create_network = true
    subnet_pub_count = 3

    geo_site       = var.geo_site
    geo_deployment = var.geo_deployment

    # External load balancer node
    #haproxy_external_node_count = 1
    #haproxy_external_instance_type = "c5.xlarge"
    #haproxy_external_elastic_ip_allocation_ids = [var.external_ip_allocation]

    # Internal Load balancer node
    #haproxy_internal_node_count = 1
    #haproxy_internal_instance_type = "c5.large"

    ######## AWS external network load balancer ####
    elb_external_create = true

    ######## AWS Internal Netwrok LB ##############
    elb_internal_create = true
   
    ################ Redis (elasticache) ###############
    elasticache_redis_instance_type = "m5.2xlarge"
    elasticache_redis_node_count = 1 
    elasticache_redis_password = "Gitlabjdp3kGitlabjdp3k"
       
    ###### RDS GITLAB Postgres ##########
    rds_postgres_instance_type= "m5.xlarge"
    rds_postgres_password="Gitlabjdp3k"
    rds_postgres_backup_retention_period = 1
    rds_postgres_allocated_storage=300
 
    ############# gitaly ###############
    gitaly_node_count = 3
    gitaly_instance_type = "m5.xlarge"
        
    ############## praefect ############
    praefect_node_count = 3
    praefect_instance_type = "c5.large"
    
    ########## RDS Praefect Postgres ############
    rds_praefect_postgres_instance_type="m5.xlarge"
    rds_praefect_postgres_password="Gitlabjdp3k"
    rds_praefect_postgres_allocated_storage=300
        
    ############## rails ###############
    gitlab_rails_node_count = 2
    gitlab_rails_instance_type = "c5.2xlarge"
            
    ############## sidekiq ###############
    sidekiq_node_count = 1
    sidekiq_instance_type = "m5.xlarge"

}

output "gitlab_ref_arch_aws" {
  value = module.gitlab_ref_arch_aws
}
