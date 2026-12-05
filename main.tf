locals {
  # Common tags shared by all infrastructure modules.
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    Owner       = var.owner
    ManagedBy   = "Terraform"
  }
}

# ---------------------------------------------------------
# 1. VPC Module
# ---------------------------------------------------------

module "vpc" {
  source = "./modules/vpc"

  project_name = var.project_name
  environment  = var.environment

  vpc_cidr              = var.vpc_cidr
  availability_zones    = var.availability_zones
  public_subnet_cidrs   = var.public_subnet_cidrs
  app_subnet_cidrs      = var.app_subnet_cidrs
  database_subnet_cidrs = var.database_subnet_cidrs

  tags = local.common_tags
}

# ---------------------------------------------------------
# 2. Security Module
# ---------------------------------------------------------

module "security" {
  source = "./modules/security"

  project_name = var.project_name
  environment  = var.environment

  vpc_id     = module.vpc.vpc_id
  admin_cidr = var.admin_cidr

  app_port      = 80
  database_port = 5432

  tags = local.common_tags
}

# ---------------------------------------------------------
# 3. Bastion Module
# ---------------------------------------------------------

module "bastion" {
  source = "./modules/bastion"

  project_name = var.project_name
  environment  = var.environment

  subnet_id         = module.vpc.public_subnet_ids[0]
  security_group_id = module.security.bastion_security_group_id

  instance_type       = var.bastion_instance_type
  ssh_public_key_path = var.ssh_public_key_path

  tags = local.common_tags
}

# ---------------------------------------------------------
# 4. Compute Module
# ---------------------------------------------------------

module "compute" {
  source = "./modules/compute"

  project_name = var.project_name
  environment  = var.environment

  subnet_ids        = module.vpc.app_subnet_ids
  security_group_id = module.security.app_security_group_id

  instance_type = var.app_instance_type
  key_name      = module.bastion.key_name

  app_port = 80

  tags = local.common_tags
}

# ---------------------------------------------------------
# 5. Database Module
# ---------------------------------------------------------

module "database" {
  source = "./modules/database"

  project_name = var.project_name
  environment  = var.environment

  subnet_ids        = module.vpc.database_subnet_ids
  security_group_id = module.security.database_security_group_id

  database_name = var.db_name
  username      = var.db_username
  password      = var.db_password

  instance_class    = var.db_instance_class
  allocated_storage = 20

  tags = local.common_tags
}

# ---------------------------------------------------------
# 6. ALB Module
# ---------------------------------------------------------

module "alb" {
  source = "./modules/alb"

  project_name = var.project_name
  environment  = var.environment

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.public_subnet_ids

  security_group_id = module.security.alb_security_group_id
  instance_ids      = module.compute.instance_ids

  app_port          = 80
  health_check_path = "/"

  tags = local.common_tags
}
