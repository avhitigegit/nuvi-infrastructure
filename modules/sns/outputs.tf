# NOTE: Actual SMS sending uses the IAM user credentials provisioned by the
# iam module (app_access_key_id + app_access_key_secret). Store those in
# SSM Parameter Store and inject them into the application at runtime.

output "sms_monthly_spend_limit" {
  description = "Configured monthly SMS spend limit in USD"
  value       = var.sms_monthly_spend_limit
}
