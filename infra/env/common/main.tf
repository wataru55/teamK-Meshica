locals {
  service_name = "meshica"
}

module "vpc" {
  source           = "../../modules/vpc"
  service_name     = local.service_name
  env              = "common"
  vpc_cidr_block   = "10.0.0.0/16"
  nat_gateway_mode = "single"
  subnet_cidrs = {
    public     = ["10.0.1.0/24", "10.0.2.0/24"]
    private    = ["10.0.10.0/24", "10.0.11.0/24"]
    private_db = ["10.0.20.0/24", "10.0.21.0/24"]
  }
}
