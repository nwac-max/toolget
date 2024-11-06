variable "prefix" {
  type = string
}

variable "node_type" {
  type = string
}

variable "node_count" {
  type    = number
  default = 1
}

variable "elastic_ip_allocation_ids" {
  type    = list(string)
  default = []
}

variable "ami_id" {
  type    = string
  default = null
}

variable "iam_instance_policy_arns" {
  type    = list(string)
  default = []
}

variable "iam_permissions_boundary_arn" {
  type    = string
  default = null
}

variable "iam_identifier_path" {
  type    = string
  default = null
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "security_group_ids" {
  type    = list(string)
  default = []
}

variable "ssh_key_name" {
  type    = string
  default = null
}

variable "disk_type" {
  type    = string
  default = "gp3"
}

variable "disk_size" {
  type    = string
  default = "100"
}

variable "disk_iops" {
  type    = number
  default = null
}

variable "disk_encrypt" {
  type    = bool
  default = false
}

variable "disk_kms_key_arn" {
  type    = string
  default = null
}

variable "data_disks" {
  type    = any
  default = []
}

variable "label_secondaries" {
  type    = bool
  default = false
}

variable "geo_site" {
  type    = string
  default = null
}

variable "geo_deployment" {
  type    = string
  default = null
}

variable "subnet_ids" {
  type    = list(string)
  default = null
}

variable "additional_tags" {
  type    = map(any)
  default = {}
}

variable "disk_delete_on_termination" {
  type    = bool
  default = null
}

variable "user_data_base64" {
  type        = string
  default     = null
  description = "Custom EC2 user data. See https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/user-data.html for more information"
}

variable "iam_profile_name" {
  type        = string
  default     = null
  description = "Name of the IAM profile to attach to the EC2 instance. If left null, no IAM profile will be attached."
}

variable "create_iam_roles" {
  type        = bool
  default     = true
  description = "Create IAM roles for DLM and EC2 instance if they don't exist. If false, use custom IAM roles."
}

variable "gitlab_dlm_custom_role_name" {
  type        = string
  default     = null
  description = "Name of the IAM role to use for DLM. If left null, no IAM role will be used."
}
variable "node_name" {
  type = string
}