locals {
  vpc_name = var.vpc_name
  azs      = slice(data.aws_availability_zones.azs.names, 0, 2)
}


module "vpc" {
  source               = "terraform-aws-modules/vpc/aws"
  version              = "6.6.1"
  azs                  = local.azs
  cidr                 = var.vpc_cidr
  create_igw           = true
  enable_dns_hostnames = true
  enable_dns_support   = true
  enable_nat_gateway   = true
  single_nat_gateway   = true
  public_subnets       = var.public_subnets_cidrs
  private_subnets      = var.private_subnets_cidrs
  enable_dhcp_options  = true
  name                 = var.vpc_name
}
