output "app_user_name" {
  description = "Name of the IAM user for the application"
  value       = aws_iam_user.app_user.name
}

output "app_access_key_id" {
  description = "AWS access key ID for the application IAM user"
  value       = aws_iam_access_key.app_user.id
}

output "app_access_key_secret" {
  description = "AWS secret access key for the application IAM user — store in SSM Parameter Store"
  value       = aws_iam_access_key.app_user.secret
  sensitive   = true
}
