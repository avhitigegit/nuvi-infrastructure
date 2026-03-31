# =============================================================================
# SES MODULE — nuvi
# Configures SES v2 email identity and configuration set for transactional email
#
# After apply:
#   - Check the inbox of var.ses_from_email and click the verification link.
#   - For domain-level sending (recommended for prod), replace the email identity
#     with aws_sesv2_email_identity using your domain, then add the CNAME/TXT
#     DNS records that AWS provides to your DNS provider.
# =============================================================================

# -----------------------------------------------------------------------------
# Email Identity — the "From" address used by the NUVI application
# After apply, check your email inbox to verify the address.
# For domain-level sending, use aws_sesv2_email_identity with the domain
# and add the provided DNS records to your DNS zone.
# -----------------------------------------------------------------------------
resource "aws_sesv2_email_identity" "sender" {
  email_identity = var.ses_from_email

  tags = {
    Name        = "nuvi-${var.environment}-ses-identity"
    Project     = "nuvi"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# Configuration Set — groups sending events for tracking/monitoring
# -----------------------------------------------------------------------------
resource "aws_sesv2_configuration_set" "main" {
  configuration_set_name = "nuvi-${var.environment}-config-set"

  sending_options {
    sending_enabled = true
  }

  suppression_options {
    suppressed_reasons = ["BOUNCE", "COMPLAINT"]
  }

  tags = {
    Name        = "nuvi-${var.environment}-config-set"
    Project     = "nuvi"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# Event Destination — send bounce/complaint events to CloudWatch
# TODO: Wire up a CloudWatch log group or SNS topic to act on bounce/complaint
# events. High bounce/complaint rates will damage your SES sender reputation.
# Uncomment and configure the CloudWatch destination below once your
# CloudWatch log group is created.
# -----------------------------------------------------------------------------
resource "aws_sesv2_configuration_set_event_destination" "cloudwatch" {
  configuration_set_name = aws_sesv2_configuration_set.main.configuration_set_name
  event_destination_name = "nuvi-${var.environment}-cloudwatch-dest"

  event_destination {
    enabled = true

    matching_event_types = [
      "BOUNCE",
      "COMPLAINT",
      "DELIVERY",
      "SEND",
    ]

    # CloudWatch destination — publishes metrics for each event type
    # REPLACE: update value_dimension_name and default_value as needed
    cloud_watch_destination {
      dimension_configuration {
        default_dimension_value = var.environment
        dimension_name          = "Environment"
        dimension_value_source  = "MESSAGE_TAG"
      }
    }
  }
}
