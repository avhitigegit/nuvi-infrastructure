# =============================================================================
# NUVI — Development Environment
# =============================================================================

module "vpc" {
  source = "../../modules/vpc"

  environment          = "dev"
  vpc_cidr             = "10.0.0.0/16"
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
  availability_zones   = ["ap-south-1a", "ap-south-1b"]
}

module "ec2" {
  source = "../../modules/ec2"

  environment           = "dev"
  ami_id                = var.ami_id
  instance_type         = "t3.small"
  public_subnet_id      = module.vpc.public_subnet_ids[0]
  ec2_security_group_id = module.vpc.ec2_security_group_id
  key_name              = var.key_name
}

module "rds" {
  source = "../../modules/rds"

  environment             = "dev"
  private_subnet_ids      = module.vpc.private_subnet_ids
  rds_security_group_id   = module.vpc.rds_security_group_id
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  db_username             = var.db_username
  db_password             = var.db_password
  skip_final_snapshot     = true
  backup_retention_period = 1
  multi_az                = false
  deletion_protection     = false
}

module "s3" {
  source = "../../modules/s3"

  environment   = "dev"
  bucket_name   = var.s3_bucket_name
  force_destroy = true
}

module "elasticache" {
  source = "../../modules/elasticache"

  environment                   = "dev"
  private_subnet_ids            = module.vpc.private_subnet_ids
  elasticache_security_group_id = module.vpc.elasticache_security_group_id
  node_type                     = "cache.t3.micro"
  num_cache_clusters            = 1
  redis_auth_token               = var.redis_auth_token
  automatic_failover_enabled    = false
  multi_az_enabled              = false
}

module "ses" {
  source = "../../modules/ses"

  environment    = "dev"
  ses_from_email = var.ses_from_email
}

module "sns" {
  source = "../../modules/sns"

  environment             = "dev"
  sms_monthly_spend_limit = "5"
}

module "iam" {
  source = "../../modules/iam"

  environment    = "dev"
  s3_bucket_name = module.s3.bucket_name
}

module "cloudwatch" {
  source = "../../modules/cloudwatch"

  environment        = "dev"
  log_retention_days = 7
}
