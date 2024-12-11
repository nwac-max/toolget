variable "prefix" {
    default = "jdpsite2"
}

variable "region" {
    default = "us-west-2"
}

variable "ssh_public_key_file" {
    default = "../../../../keys/id_rsa.pub"
}

# This can be found in the Elastic IPs section site2
variable "external_ip_allocation" {
    default = "eipalloc-00b0b565e8d361373"
}

variable "geo_site" {
  default = "jdpgeosite2"
}

variable "geo_deployment" {
  default = "jdpgeo"
}