variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
}

variable "s3_bucket_name" {
  description = "Name of the NUVI S3 bucket — used to scope S3 IAM permissions"
  type        = string
}
