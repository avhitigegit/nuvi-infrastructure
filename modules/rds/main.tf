# =============================================================================
# RDS MODULE — nuvi
# Creates MySQL 8.0 RDS instance in private subnets
# =============================================================================

# -----------------------------------------------------------------------------
# DB Subnet Group — spans private subnets for high availability
# -----------------------------------------------------------------------------
resource "aws_db_subnet_group" "main" {
  name       = "nuvi-${var.environment}-db-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name        = "nuvi-${var.environment}-db-subnet-group"
    Project     = "nuvi"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# RDS MySQL 8.0 Instance
# -----------------------------------------------------------------------------
resource "aws_db_instance" "mysql" {
  identifier = "nuvi-${var.environment}-db"

  engine         = "mysql"
  engine_version = "8.0"

  instance_class    = var.instance_class
  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = "online_renting"
  username = var.db_username
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.rds_security_group_id]

  # Availability & durability
  multi_az                = var.multi_az
  backup_retention_period = var.backup_retention_period
  backup_window           = "02:00-03:00"
  maintenance_window      = "sun:04:00-sun:05:00"

  # Access
  publicly_accessible = false

  # Lifecycle
  skip_final_snapshot = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "nuvi-${var.environment}-db-final-snapshot"
  deletion_protection = var.deletion_protection

  # Performance Insights (optional but recommended for prod)
  # performance_insights_enabled = true  # UNCOMMENT for prod

  tags = {
    Name        = "nuvi-${var.environment}-db"
    Project     = "nuvi"
    Environment = var.environment
  }
}
