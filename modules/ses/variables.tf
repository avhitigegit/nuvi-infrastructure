variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
}

variable "ses_from_email" {
  description = "Email address or domain to verify in SES. For email address: verification link is sent to inbox. For domain: DNS records must be added."
  type        = string
  # Example: "noreply@yourdomain.com"  # REPLACE with your actual sender email
}
