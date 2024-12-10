variable "prefix" {
    default = "gitlab-sudjdp-3k-site2"
}

variable "region" {
    default = "us-west-1"
}

variable "ssh_public_key_file" {
    default = "../../../../keys/id_rsa.pub"
}

# This can be found in the Elastic IPs section site2
variable "external_ip_allocation" {
    default = "eipalloc-0b7aae051a8d66deb"
}

variable "geo_site" {
  default = "sudjdp-3k-geo-site2"
}

variable "geo_deployment" {
  default = "sudjdp-3k-geo-deployment"
}