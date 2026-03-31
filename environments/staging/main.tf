# =============================================================================
# NUVI — Staging Environment
# =============================================================================

module "vpc" {
  source = "../../modules/vpc"

  environment          = "staging"
  vpc_cidr             = "10.1.0.0/16"
  public_subnet_cidrs  = ["10.1.1.0/24", "10.1.2.0/24"]
  private_subnet_cidrs = ["10.1.11.0/24", "10.1.12.0/24"]
  availability_zones   = ["ap-south-1a", "ap-south-1b"]
}

module "ec2" {
  source = "../../modules/ec2"

  environment           = "staging"
  ami_id                = var.ami_id
  instance_type         = "t3.medium"
  public_subnet_id      = module.vpc.public_subnet_ids[0]
  ec2_security_group_id = module.vpc.ec2_security_group_id
  key_name              = var.key_name
}

module "rds" {
  source = "../../modules/rds"

  environment             = "staging"
  private_subnet_ids      = module.vpc.private_subnet_ids
  rds_security_group_id   = module.vpc.rds_security_group_id
  instance_class          = "db.t3.small"
  allocated_storage       = 50
  db_username             = var.db_username
  db_password             = var.db_password
  skip_final_snapshot     = true
  backup_retention_period = 3
  multi_az                = false
  deletion_protection     = false
}

module "s3" {
  source = "../../modules/s3"

  environment   = "staging"
  bucket_name   = var.s3_bucket_name
  force_destroy = false
}

module "elasticache" {
  source = "../../modules/elasticache"

  environment                   = "staging"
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

  environment    = "staging"
  ses_from_email = var.ses_from_email
}

module "sns" {
  source = "../../modules/sns"

  environment             = "staging"
  sms_monthly_spend_limit = "10"
}

module "iam" {
  source = "../../modules/iam"

  environment    = "staging"
  s3_bucket_name = module.s3.bucket_name
}

module "cloudwatch" {
  source = "../../modules/cloudwatch"

  environment        = "staging"
  log_retention_days = 14
}
