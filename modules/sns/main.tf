# =============================================================================
# SNS MODULE — nuvi
# Configures SNS SMS preferences for OTP delivery
#
# SNS SMS is used directly by the application via the AWS SDK:
#   sns.publish(PhoneNumber="+91XXXXXXXXXX", Message="Your OTP is: 123456")
# No SNS topic is needed for OTP delivery — messages go directly to phone numbers.
# Ensure the AWS region supports SMS sending: ap-south-1 (Mumbai) DOES support it.
#
# The IAM user credentials (from the iam module) are used by the app to call
# sns:Publish. Store those credentials in SSM Parameter Store, not in code.
# =============================================================================

resource "aws_sns_sms_preferences" "main" {
  monthly_spend_limit   = var.sms_monthly_spend_limit
  default_sender_id     = "NUVI"          # Alphanumeric sender ID (max 11 chars) — may require registration in some countries
  default_sms_type      = "Transactional" # Transactional = highest priority, not promotional
  usage_report_s3_bucket = ""             # OPTIONAL: set to an S3 bucket name to receive SMS usage reports
}
