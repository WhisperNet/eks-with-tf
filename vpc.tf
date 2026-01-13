provider "aws" {
  region = "us-east-1"
}

variable vpc_cidr_block {
    default = "10.10.0.0/16"
}
variable private_subnet_cidr_blocks {
    default = ["10.10.1.0/24","10.10.2.0/24","10.10.3.0/24"]
}
variable public_subnet_cidr_blocks {
    default = ["10.10.4.0/24","10.10.5.0/24","10.10.6.0/24"]
}

data "aws_availability_zones" "azs" { }

module "myapp-vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.5.1"

  name = "my-tf-eks-vpc"
  cidr = var.vpc_cidr_block
  private_subnets = var.private_subnet_cidr_blocks
  public_subnets = var.public_subnet_cidr_blocks
  azs = data.aws_availability_zones.azs.names

  enable_nat_gateway = true
  single_nat_gateway = true
  enable_dns_hostnames = true

   tags = {
    "kubernetes.io/cluster/my-tf-eks-cluster" = "shared"
  }

  public_subnet_tags = {
    "kubernetes.io/cluster/my-tf-eks-cluster" = "shared"
    "kubernetes.io/role/elb" = 1
  }

  private_subnet_tags = {
    "kubernetes.io/cluster/my-tf-eks-cluster" = "shared"
    "kubernetes.io/role/internal-elb" = 1
  }

}
