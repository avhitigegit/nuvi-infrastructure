variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for the ElastiCache subnet group"
  type        = list(string)
}

variable "elasticache_security_group_id" {
  description = "ID of the ElastiCache security group"
  type        = string
}

variable "node_type" {
  description = "ElastiCache node type"
  type        = string
  default     = "cache.t3.micro"
}

variable "num_cache_clusters" {
  description = "Number of cache clusters (nodes) in the replication group. Use >= 2 with automatic_failover_enabled"
  type        = number
  default     = 1
}

variable "redis_auth_token" {
  description = "AUTH token for Redis — minimum 16 characters, used for password authentication over TLS"
  type        = string
  sensitive   = true
}

variable "automatic_failover_enabled" {
  description = "Enable automatic failover (requires num_cache_clusters >= 2, recommended for prod)"
  type        = bool
  default     = false
}

variable "multi_az_enabled" {
  description = "Enable Multi-AZ (requires automatic_failover_enabled = true, recommended for prod)"
  type        = bool
  default     = false
}
