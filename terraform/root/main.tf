module "vpc" {
  source       = "../modules/vpc"
  project_name = var.project_name
  environment  = var.environment
}

module "iam" {
  source       = "../modules/iam"
  project_name = var.project_name
}

module "dns" {
  source      = "../modules/dns"
  domain_name = var.domain_name
}

module "rds" {
  source             = "../modules/rds"
  project_name       = var.project_name
  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = [module.vpc.private_subnet_id, module.vpc.private_subnet_b_id]
  db_password        = var.db_password
}
