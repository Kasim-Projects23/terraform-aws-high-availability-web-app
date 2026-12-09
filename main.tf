module "networking" {
  source = "./modules/networking"

  project_name = var.project_name
  vpc_cidr     = var.vpc_cidr
  subnets      = var.subnets
  nat_subnet   = var.nat_subnet
}