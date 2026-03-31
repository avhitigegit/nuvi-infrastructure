# =============================================================================
# ELASTICACHE MODULE — nuvi
# Creates Redis 7.0 replication group with TLS and AUTH token
# =============================================================================

# -----------------------------------------------------------------------------
# ElastiCache Subnet Group — uses private subnets
# -----------------------------------------------------------------------------
resource "aws_elasticache_subnet_group" "main" {
  name       = "nuvi-${var.environment}-redis-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name        = "nuvi-${var.environment}-redis-subnet-group"
    Project     = "nuvi"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# Redis Replication Group
# TLS (transit_encryption_enabled) and AUTH token are both enabled for security
# -----------------------------------------------------------------------------
resource "aws_elasticache_replication_group" "redis" {
  replication_group_id = "nuvi-${var.environment}-redis"
  description          = "NUVI ${var.environment} Redis cache — session store and OTP cache"

  node_type            = var.node_type
  num_cache_clusters   = var.num_cache_clusters
  engine               = "redis"
  engine_version       = "7.0"
  port                 = 6379
  parameter_group_name = "default.redis7"

  subnet_group_name  = aws_elasticache_subnet_group.main.name
  security_group_ids = [var.elasticache_security_group_id]

  # Encryption
  at_rest_encryption_enabled  = true
  transit_encryption_enabled  = true  # Requires SSL client connection
  auth_token                  = var.redis_auth_token

  # High availability (set to true for prod, requires num_cache_clusters >= 2)
  automatic_failover_enabled = var.automatic_failover_enabled
  multi_az_enabled           = var.multi_az_enabled

  # Maintenance
  maintenance_window       = "sun:05:00-sun:06:00"
  snapshot_retention_limit = 1
  snapshot_window          = "03:00-04:00"

  apply_immediately = var.environment != "prod"

  tags = {
    Name        = "nuvi-${var.environment}-redis"
    Project     = "nuvi"
    Environment = var.environment
  }
}
