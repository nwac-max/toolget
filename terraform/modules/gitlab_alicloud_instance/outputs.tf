output "hostname_list" {
  value = join(",", alicloud_instance.gitlab.*.instance_name)
}

output "ecs_ids" {
  value = join(",", alicloud_instance.gitlab.*.id)
}

output "ecs_public_ip" {
  value = join(",", alicloud_instance.gitlab.*.public_ip)
}

output "tags" {
  value = jsonencode(alicloud_instance.gitlab.*.tags)
}
