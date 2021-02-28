resource "alicloud_vswitch" "vswitches" {
  count             = length(var.k8s_vswitch_ids) > 0 ? 0 : length(var.k8s_vswitch_cidrs)
  vpc_id            = alicloud_vpc.vpc.id
  cidr_block        = element(var.k8s_vswitch_cidrs, count.index)
  availability_zone = data.alicloud_zones.zones_ds.zones[count.index % length(data.alicloud_zones.zones_ds.zones)]["id"]

  name = format(
    "%s-%s",
    var.prefix,
    format(var.number_format, count.index + 1),
  )
}

resource "alicloud_nat_gateway" "default" {
  count  = var.new_nat_gateway == "true" ? 1 : 0
  vpc_id = alicloud_vpc.vpc.id
  name   = var.prefix
}

resource "alicloud_eip" "default" {
  count     = var.new_nat_gateway == "true" ? 1 : 0
  bandwidth = 10
}

resource "alicloud_eip_association" "default" {
  count         = var.new_nat_gateway == "true" ? 1 : 0
  allocation_id = alicloud_eip.default[0].id
  instance_id   = alicloud_nat_gateway.default[0].id
}

resource "alicloud_snat_entry" "default" {
  count         = var.new_nat_gateway == "false" ? 0 : length(var.k8s_vswitch_ids) > 0 ? length(var.k8s_vswitch_ids) : length(var.k8s_vswitch_cidrs)
  snat_table_id = alicloud_nat_gateway.default[0].snat_table_ids
  source_vswitch_id = length(var.k8s_vswitch_ids) > 0 ? split(",", join(",", var.k8s_vswitch_ids))[count.index % length(split(",", join(",", var.k8s_vswitch_ids)))] : length(var.k8s_vswitch_cidrs) < 1 ? "" : split(",", join(",", alicloud_vswitch.vswitches.*.id))[count.index % length(split(",", join(",", alicloud_vswitch.vswitches.*.id)))]
  snat_ip = alicloud_eip.default[0].ip_address
}

resource "alicloud_cs_managed_kubernetes" "k8s" {
  count = var.k8s_number
  name = var.k8s_name_prefix == "" ? format(
    "%s-%s",
    var.prefix,
    format(var.number_format, count.index + 1),
    ) : format(
    "%s-%s",
    var.k8s_name_prefix,
    format(var.number_format, count.index + 1),
  )
  worker_vswitch_ids = [length(var.k8s_vswitch_ids) > 0 ? split(",", join(",", var.k8s_vswitch_ids))[count.index % length(split(",", join(",", var.k8s_vswitch_ids)))] : length(var.k8s_vswitch_cidrs) < 1 ? "" : split(",", join(",", alicloud_vswitch.vswitches.*.id))[count.index % length(split(",", join(",", alicloud_vswitch.vswitches.*.id)))]]
  new_nat_gateway       = true
  worker_instance_types = [var.worker_instance_type == "" ? data.alicloud_instance_types.instance_type.instance_types[0].id : var.worker_instance_type]
  worker_number        = var.k8s_worker_number
  worker_disk_category  = var.worker_disk_category
  worker_disk_size      = var.worker_disk_size
  password              = var.ecs_password
  pod_cidr              = var.k8s_pod_cidr
  service_cidr          = var.k8s_service_cidr
  enable_ssh            = true
  install_cloud_monitor = true
  depends_on = [alicloud_snat_entry.default]
}
