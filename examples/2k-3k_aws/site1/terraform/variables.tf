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
variable "external_ip_allocation" {
    default = "eipalloc-062c0397231ce07f1"
}

variable "geo_site" {
  default = "jdpgeosite1"
}

variable "geo_deployment" {
  default = "jdpgeo"
}
