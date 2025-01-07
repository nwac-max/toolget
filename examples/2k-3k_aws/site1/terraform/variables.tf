variable "prefix" {
    default = "jdpsite1"
}

variable "region" {
    default = "us-east-1"
}

variable "ssh_public_key_file" {
    default = "../../../../keys/id_rsa.pub"
}

# This can be found in the Elastic IPs section site1
#variable "external_ip_allocation" {
#    default = "eipalloc-062c0397231ce07f1"
#}

variable "geo_site" {
  default = "jdpgeosite1"
}

variable "geo_deployment" {
  default = "jdpgeo"
}

variable "rds_praefect_postgres_allocated_storage" {
  type    = number
  default = 300
}
variable "rds_praefect_postgres_max_allocated_storage" {
  type    = number
  default = 1000
}

variable "rds_postgres_allocated_storage" {
  type    = number
  default = 300
}
variable "rds_postgres_max_allocated_storage" {
  type    = number
  default = 1000
}

## External Network LB
variable "elb_external_create" {
  type    = bool
  default = false
}

##Internal Application LB
variable "alb_internal_create" {
  type    = bool
  default = false
}

variable "alb_ssl_policy" {
  type = string
  default = "ELBSecurityPolicy-TLS13-1-2-2021-06"
}