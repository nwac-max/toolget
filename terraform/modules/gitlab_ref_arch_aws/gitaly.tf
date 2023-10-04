module "gitaly" {
  source = "../gitlab_aws_instance"

  prefix          = var.prefix
  node_type       = "gitaly"
  node_count      = var.gitaly_node_count
  additional_tags = var.additional_tags

  instance_type              = var.gitaly_instance_type
  ami_id                     = var.ami_id != null ? var.ami_id : data.aws_ami.ubuntu_default[0].id
  disk_size                  = coalesce(var.gitaly_disk_size, var.default_disk_size)
  disk_type                  = coalesce(var.gitaly_disk_type, var.default_disk_type)
  disk_iops                  = var.gitaly_disk_iops
  disk_encrypt               = coalesce(var.gitaly_disk_encrypt, var.default_disk_encrypt)
  disk_kms_key_arn           = var.gitaly_disk_kms_key_arn != null ? var.gitaly_disk_kms_key_arn : var.default_kms_key_arn
  disk_delete_on_termination = var.gitaly_disk_delete_on_termination != null ? var.gitaly_disk_delete_on_termination : var.default_disk_delete_on_termination
  data_disks                 = var.gitaly_data_disks
  subnet_ids                 = local.backend_subnet_ids
  iam_profile_name           = var.default_iam_profile_name == null ? (var.gitaly_iam_profile_name == null ? null : var.gitaly_iam_profile_name ) : var.default_iam_profile_name

  iam_instance_policy_arns = flatten([
    var.default_iam_instance_policy_arns,
    var.gitaly_iam_instance_policy_arns
  ])
  iam_identifier_path          = var.default_iam_identifier_path
  iam_permissions_boundary_arn = var.default_iam_permissions_boundary_arn

  ssh_key_name = try(aws_key_pair.ssh_key[0].key_name, null)
  security_group_ids = flatten([
    try(aws_security_group.gitlab_internal_networking[0].id, ""),
    try(aws_security_group.gitlab_external_ssh[0].id, null),
    var.default_custom_security_group_ids,
    var.gitaly_custom_security_group_ids,
  ])

  geo_site       = var.geo_site
  geo_deployment = var.geo_deployment

  label_secondaries = true
}

output "gitaly" {
  value = module.gitaly
}
