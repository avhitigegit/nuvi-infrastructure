output "redis_endpoint" {
  description = "Primary endpoint address for Redis (use for read/write in single-node or with failover)"
  value       = aws_elasticache_replication_group.redis.primary_endpoint_address
}

output "redis_port" {
  description = "Port Redis is listening on"
  value       = 6379
}

output "redis_configuration_endpoint_address" {
  description = "Configuration endpoint address (used for cluster mode clients)"
  value       = aws_elasticache_replication_group.redis.configuration_endpoint_address
}
