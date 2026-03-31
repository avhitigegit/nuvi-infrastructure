# =============================================================================
# IAM MODULE — nuvi
# Creates a least-privilege IAM user for the application (S3, SES, SNS only)
#
# Access key ID and secret are stored in Terraform state (S3 backend, encrypted).
# Retrieve with:
#   terraform output -raw app_access_key_secret
#
# IMPORTANT: Store these credentials in AWS SSM Parameter Store, not in code:
#   aws ssm put-parameter --name /nuvi/<env>/aws_access_key_id     --value "<id>"     --type SecureString
#   aws ssm put-parameter --name /nuvi/<env>/aws_secret_access_key --value "<secret>" --type SecureString
# Then load them in the application at startup, never hardcode them.
# =============================================================================

# -----------------------------------------------------------------------------
# IAM User — application service account
# -----------------------------------------------------------------------------
resource "aws_iam_user" "app_user" {
  name = "nuvi-${var.environment}-app-user"

  tags = {
    Name        = "nuvi-${var.environment}-app-user"
    Project     = "nuvi"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# Access Key — programmatic access credentials for the application
# -----------------------------------------------------------------------------
resource "aws_iam_access_key" "app_user" {
  user = aws_iam_user.app_user.name
}

# -----------------------------------------------------------------------------
# IAM Policy — least privilege: S3 (scoped to NUVI bucket), SES, SNS
# -----------------------------------------------------------------------------
resource "aws_iam_policy" "app_policy" {
  name        = "nuvi-${var.environment}-app-policy"
  description = "Least-privilege policy for NUVI ${var.environment} application: S3, SES, SNS"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "S3BucketAccess"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject",
        ]
        Resource = [
          "arn:aws:s3:::${var.s3_bucket_name}",
          "arn:aws:s3:::${var.s3_bucket_name}/*",
        ]
      },
      {
        Sid    = "SESEmailSending"
        Effect = "Allow"
        Action = [
          "ses:SendEmail",
          "ses:SendRawEmail",
        ]
        Resource = ["*"]
        # TODO (hardening): Scope Resource to the specific SES identity ARN
        # e.g. "arn:aws:ses:ap-south-1:ACCOUNT_ID:identity/noreply@yourdomain.com"
      },
      {
        Sid    = "SNSSMSSending"
        Effect = "Allow"
        Action = [
          "sns:Publish",
        ]
        Resource = ["*"]
        # NOTE: sns:Publish to a phone number (direct SMS) cannot be scoped to
        # a specific resource ARN — "*" is required for direct phone number publishing.
      },
    ]
  })

  tags = {
    Name        = "nuvi-${var.environment}-app-policy"
    Project     = "nuvi"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# Attach policy to user
# -----------------------------------------------------------------------------
resource "aws_iam_user_policy_attachment" "app_user" {
  user       = aws_iam_user.app_user.name
  policy_arn = aws_iam_policy.app_policy.arn
}
