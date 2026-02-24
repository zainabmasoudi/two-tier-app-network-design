data "http" "my_ip" {
  url = "https://checkip.amazonaws.com"
}
locals {
  my_ip = chomp(trimspace(data.http.my_ip.data))
}
module "vpc" {
  source = "../../modules/vpc"

  vpc_cidr           = var.vpc_cidr          
  public_subnets     = var.public_subnets
  private_subnets    = var.private_subnets
  availability_zones = var.availability_zones
}
module "security-groups" {
  source  = "../../modules/security-groups"
  vpc_id  = module.vpc.vpc_id
  my_ip   = local.my_ip
  db_port = 3306
}

module "rds" {
  source             = "../../modules/rds"
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  rds_sg_id          = module.security-groups.rds_sg_id

  db_name     = var.db_name
  db_username = var.db_username
  db_password = var.db_password
}

module "alb" {
  source            = "../../modules/alb"
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  alb_sg_id         = module.security-groups.alb_sg_id
}

module "asg" {
  source               = "../../modules/asg"
  vpc_id               = module.vpc.vpc_id
  public_subnet_ids    = module.vpc.public_subnet_ids

  ec2_sg_id            = module.security-groups.ec2_sg_id
  alb_target_group_arn = module.alb.target_group_arn

  db_host              = module.rds.rds_endpoint
  db_name              = module.rds.db_name
  db_user              = module.rds.db_username
  db_password          = var.db_password

  instance_type        = var.instance_type
  ami_id               = var.ami_id
}
