output "ec2_public_ip" {
  description = "Elastic IP address of the NUVI app server"
  value       = module.ec2.public_ip
}

output "rds_host" {
  description = "Hostname of the RDS MySQL instance"
  value       = module.rds.db_host
}

output "redis_endpoint" {
  description = "Primary endpoint address of the Redis cluster"
  value       = module.elasticache.redis_endpoint
}

output "s3_bucket_name" {
  description = "Name of the NUVI S3 bucket"
  value       = module.s3.bucket_name
}

output "app_access_key_id" {
  description = "AWS access key ID for the application IAM user"
  value       = module.iam.app_access_key_id
}

output "app_access_key_secret" {
  description = "AWS secret access key for the application IAM user — store in SSM Parameter Store"
  value       = module.iam.app_access_key_secret
  sensitive   = true
}

output "cloudwatch_log_group" {
  description = "Name of the CloudWatch log group for application logs"
  value       = module.cloudwatch.log_group_name
}
