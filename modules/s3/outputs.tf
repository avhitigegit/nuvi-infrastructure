output "bucket_id" {
  description = "Name/ID of the S3 bucket"
  value       = aws_s3_bucket.nuvi_bucket.id
}

output "bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.nuvi_bucket.arn
}

output "bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.nuvi_bucket.bucket
}

output "bucket_regional_domain_name" {
  description = "Regional domain name of the bucket (for use with CloudFront or pre-signed URLs)"
  value       = aws_s3_bucket.nuvi_bucket.bucket_regional_domain_name
}
