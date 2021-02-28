data "alicloud_instance_types" "instance_type" {
  instance_type_family = var.instance_type_family
  cpu_core_count       = var.cpu_core_count
  memory_size          = var.memory_size
}

data "alicloud_zones" "zones_ds" {
  available_instance_type = data.alicloud_instance_types.instance_type.instance_types[0].id
}

resource "alicloud_vpc" "vpc" {
  cidr_block = var.vpc_cidr
}

resource "alicloud_vswitch" "vswitch" {
  vpc_id            = alicloud_vpc.vpc.id
  cidr_block        = var.vswitch_cidr
  availability_zone = data.alicloud_zones.zones_ds.zones[0].id
}

resource "alicloud_security_group" "gitlab_external_ssh" {
  name                = "${var.prefix}-external-ssh-networking"
  description         = "${var.prefix}-external-ssh-networking group"
  vpc_id              = alicloud_vpc.vpc.id
  inner_access_policy = "Accept"
}

resource "alicloud_security_group_rule" "allow_ssh" {
  type              = "ingress"
  ip_protocol       = "tcp"
  nic_type          = "intranet"
  policy            = "accept"
  port_range        = "22/22"
  priority          = 1
  security_group_id = alicloud_security_group.gitlab_external_ssh.id
  cidr_ip           = "0.0.0.0/0"
}
