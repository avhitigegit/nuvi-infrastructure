# =============================================================================
# NUVI — Production Environment
# High availability: Multi-AZ RDS, Redis failover, larger instance sizes
# =============================================================================

module "vpc" {
  source = "../../modules/vpc"

  environment          = "prod"
  vpc_cidr             = "10.2.0.0/16"
  public_subnet_cidrs  = ["10.2.1.0/24", "10.2.2.0/24"]
  private_subnet_cidrs = ["10.2.11.0/24", "10.2.12.0/24"]
  availability_zones   = ["ap-south-1a", "ap-south-1b"]
}

module "ec2" {
  source = "../../modules/ec2"

  environment           = "prod"
  ami_id                = var.ami_id
  instance_type         = "t3.large"
  public_subnet_id      = module.vpc.public_subnet_ids[0]
  ec2_security_group_id = module.vpc.ec2_security_group_id
  key_name              = var.key_name
}

module "rds" {
  source = "../../modules/rds"

  environment             = "prod"
  private_subnet_ids      = module.vpc.private_subnet_ids
  rds_security_group_id   = module.vpc.rds_security_group_id
  instance_class          = "db.t3.medium"
  allocated_storage       = 100
  db_username             = var.db_username
  db_password             = var.db_password
  skip_final_snapshot     = false   # Final snapshot is taken on destroy in prod
  backup_retention_period = 7
  multi_az                = true    # High availability: standby in second AZ
  deletion_protection     = true    # Prevent accidental deletion
}

module "s3" {
  source = "../../modules/s3"

  environment   = "prod"
  bucket_name   = var.s3_bucket_name
  force_destroy = false # Never allow force-destroy in prod
}

module "elasticache" {
  source = "../../modules/elasticache"

  environment                   = "prod"
  private_subnet_ids            = module.vpc.private_subnet_ids
  elasticache_security_group_id = module.vpc.elasticache_security_group_id
  node_type                     = "cache.t3.micro"
  num_cache_clusters            = 2                 # Two nodes required for automatic failover
  redis_auth_token               = var.redis_auth_token
  automatic_failover_enabled    = true              # Automatic failover to replica
  multi_az_enabled              = true              # Replica in separate AZ
}

module "ses" {
  source = "../../modules/ses"

  environment    = "prod"
  ses_from_email = var.ses_from_email
}

module "sns" {
  source = "../../modules/sns"

  environment             = "prod"
  sms_monthly_spend_limit = "50"
}

module "iam" {
  source = "../../modules/iam"

  environment    = "prod"
  s3_bucket_name = module.s3.bucket_name
}

module "cloudwatch" {
  source = "../../modules/cloudwatch"

  environment        = "prod"
  log_retention_days = 90
}
