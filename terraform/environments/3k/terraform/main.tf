terraform {
  backend "s3" {
    bucket = "3k-tfstatefile"
    key    = "3k-tfstatefile/test3k.tfstate"
    region = "us-east-2"
  }
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = var.region
}
