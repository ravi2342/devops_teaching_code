# Root Module - Orchestrates all infrastructure modules

# VPC Module
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr          = var.vpc_cidr
  availability_zone = var.availability_zone
  project_name      = var.project_name
  environment       = var.environment
}

# Security Group Module
module "security_group" {
  source = "./modules/security_group"

  vpc_id              = module.vpc.vpc_id
  ssh_allowed_cidrs   = var.ssh_allowed_cidrs
  http_allowed_cidrs  = var.http_allowed_cidrs
  https_allowed_cidrs = var.https_allowed_cidrs
  project_name        = var.project_name
  environment         = var.environment
}

# IAM Module
module "iam" {
  source = "./modules/iam"

  project_name = var.project_name
  environment  = var.environment
}

# EC2 Module
module "ec2" {
  source = "./modules/ec2"

  instance_type        = var.instance_type
  key_name             = var.key_name
  subnet_id            = module.vpc.public_subnet_id
  security_group_id    = module.security_group.security_group_id
  iam_instance_profile = module.iam.instance_profile_name
  project_name         = var.project_name
  environment          = var.environment

  # Ensure dependencies
  depends_on = [
    module.vpc,
    module.security_group,
    module.iam
  ]
}
