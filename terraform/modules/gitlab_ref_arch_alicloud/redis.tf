module "redis" {
  source = "../gitlab_alicloud_instance"

  prefix = var.prefix
  node_type = "redis"
  node_count = var.redis_node_count

  instance_type = var.redis_instance_type
  image_id = coalesce(var.image_id, data.alicloud_images.ubuntu_18_04.id)
  disk_size = coalesce(var.redis_disk_size, var.default_disk_size)

  security_group_ids = [alicloud_security_group.gitlab_external_ssh.id]
  vswitch_id = alicloud_vswitch.vswitch.id

  geo_site = var.geo_site
  geo_deployment = var.geo_deployment

  label_secondaries = true
}

output "redis" {
  value = module.redis
}
