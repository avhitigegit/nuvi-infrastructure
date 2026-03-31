variable "ami_id" {
  description = "Amazon Linux 2023 AMI ID for ap-south-1 — find current ID at https://aws.amazon.com/amazon-linux-ami/ (e.g. ami-REPLACE_WITH_ACTUAL)"
  type        = string
  # REPLACE: look up current Amazon Linux 2023 AMI for ap-south-1
}

variable "key_name" {
  description = "EC2 key pair name for SSH access — must be created in the AWS console before applying"
  type        = string
}

variable "db_username" {
  description = "Master username for the RDS MySQL instance"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Master password for the RDS MySQL instance — minimum 8 characters"
  type        = string
  sensitive   = true
}

variable "s3_bucket_name" {
  description = "Globally unique S3 bucket name — include account ID suffix for uniqueness"
  type        = string
}

variable "redis_auth_token" {
  description = "AUTH token for Redis — minimum 16 characters"
  type        = string
  sensitive   = true
}

variable "ses_from_email" {
  description = "Sender email address to verify in SES (e.g. noreply@yourdomain.com)"
  type        = string
}
