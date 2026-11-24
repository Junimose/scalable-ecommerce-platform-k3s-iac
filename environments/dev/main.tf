terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

module "vpc" {
  source = "../../modules/vpc"

  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
}

module "security" {
  source = "../../modules/security"

  project_name = var.project_name
  environment  = var.environment
  region       = var.region
  vpc_id       = module.vpc.vpc_id
  alb_port     = var.alb_port
  nodeport     = var.nodeport
  db_username  = var.db_username
  db_password  = var.db_password
  bucket_name  = var.bucket_name
}

module "ec2" {
  source = "../../modules/ec2"

  project_name             = var.project_name
  environment              = var.environment
  ami_id                   = var.ami_id
  instance_type            = var.instance_type
  key_name                 = var.key_name
  master_count             = var.master_count
  worker_count             = var.worker_count
  public_subnet_ids        = module.vpc.public_subnet_ids
  master_security_group_id = module.security.security_group_ids["master"]
  worker_security_group_id = module.security.security_group_ids["worker"]
  instance_profile_name    = module.security.instance_profile_name

  # IGW and routes must exist before nodes boot and need outbound internet
  depends_on = [module.vpc]
}

module "alb" {
  source = "../../modules/alb"

  project_name          = var.project_name
  environment           = var.environment
  alb_port              = var.alb_port
  nodeport              = var.nodeport
  vpc_id                = module.vpc.vpc_id
  public_subnet_ids     = module.vpc.public_subnet_ids
  alb_security_group_id = module.security.security_group_ids["alb"]
  worker_instance_ids   = module.ec2.worker_instance_ids
}

module "storage" {
  source = "../../modules/storage"

  project_name = var.project_name
  environment  = var.environment
  bucket_name  = var.bucket_name
}

module "dns-monitoring" {
  source = "../../modules/dns-monitoring"

  project_name            = var.project_name
  environment             = var.environment
  alb_arn_suffix          = module.alb.alb_arn_suffix
  target_group_arn_suffix = module.alb.target_group_arn_suffix
  instance_ids            = module.ec2.instance_ids
}