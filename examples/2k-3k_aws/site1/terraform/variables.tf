variable "prefix" {
    default = "gitlab-sudjdp-3k"
}

variable "region" {
    default = "us-east-1"
}

variable "ssh_public_key_file" {
    default = "../../../../keys/id_rsa.pub"
}

# This can be found in the Elastic IPs section site1
variable "external_ip_allocation" {
    default = "eipalloc-062c0397231ce07f1"
}

variable "geo_site" {
  default = "sudjdp-3k-geo-site1"
}

variable "geo_deployment" {
  default = "sudjdp-3k-geo-deployment"
}
