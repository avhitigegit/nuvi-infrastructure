variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
}

variable "sms_monthly_spend_limit" {
  description = "Monthly SMS spend limit in USD. AWS will stop sending SMS when this limit is reached."
  type        = string
  default     = "10"
}
