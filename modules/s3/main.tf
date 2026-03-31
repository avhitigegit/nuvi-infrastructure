# =============================================================================
# S3 MODULE — nuvi
# Creates a private, versioned, encrypted S3 bucket for asset storage
#
# Pre-signed URL expiry policy (enforced in APPLICATION CODE, not S3 policy):
#   items/   — pre-signed URL valid for 60 minutes
#   docs/    — pre-signed URL valid for 15 minutes (sensitive documents)
# =============================================================================

# -----------------------------------------------------------------------------
# S3 Bucket
# -----------------------------------------------------------------------------
resource "aws_s3_bucket" "nuvi_bucket" {
  bucket        = var.bucket_name
  force_destroy = var.force_destroy

  tags = {
    Name        = var.bucket_name
    Project     = "nuvi"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# Block all public access — objects are served only via pre-signed URLs
# -----------------------------------------------------------------------------
resource "aws_s3_bucket_public_access_block" "nuvi_bucket" {
  bucket = aws_s3_bucket.nuvi_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# -----------------------------------------------------------------------------
# Versioning — protect against accidental overwrites/deletes
# -----------------------------------------------------------------------------
resource "aws_s3_bucket_versioning" "nuvi_bucket" {
  bucket = aws_s3_bucket.nuvi_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# -----------------------------------------------------------------------------
# Server-side encryption — AES-256 (SSE-S3)
# -----------------------------------------------------------------------------
resource "aws_s3_bucket_server_side_encryption_configuration" "nuvi_bucket" {
  bucket = aws_s3_bucket.nuvi_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

# -----------------------------------------------------------------------------
# Lifecycle configuration — manage docs/ storage costs
#
# NOTE: Pre-signed URL expiry (items/: 60 min, docs/: 15 min) is enforced in
# application code when generating the pre-signed URL, not via S3 bucket policy.
# -----------------------------------------------------------------------------
resource "aws_s3_bucket_lifecycle_configuration" "nuvi_bucket" {
  bucket = aws_s3_bucket.nuvi_bucket.id

  # Transition old document versions to cheaper storage, then expire them
  rule {
    id     = "docs-lifecycle"
    status = "Enabled"

    filter {
      prefix = "docs/"
    }

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    expiration {
      days = 365
    }

    # Also expire non-current versions to reclaim space
    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}
