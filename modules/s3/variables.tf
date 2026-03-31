variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name — include account ID to ensure uniqueness"
  type        = string
}

variable "force_destroy" {
  description = "If true, bucket can be destroyed even if it contains objects (use true for dev only)"
  type        = bool
  default     = false
}
