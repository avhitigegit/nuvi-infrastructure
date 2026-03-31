# =============================================================================
# REMOTE BACKEND CONFIGURATION (TEMPLATE — uncomment before use)
# =============================================================================
# This file is a template. Before running `terraform init` at the root level:
#   1. Create the S3 bucket and DynamoDB table (manually or via a bootstrap script)
#   2. Replace ACCOUNT_ID with your actual AWS account ID
#   3. Uncomment the terraform block below
#
# NOTE: Each environment (dev/staging/prod) has its own backend.tf under
#       environments/<env>/backend.tf with environment-specific state keys.
#       Use those files rather than this root template for day-to-day work.
# =============================================================================

# terraform {
#   backend "s3" {
#     bucket         = "nuvi-terraform-state-ACCOUNT_ID"   # REPLACE: your AWS account ID
#     key            = "global/terraform.tfstate"
#     region         = "ap-south-1"
#     dynamodb_table = "nuvi-terraform-locks"
#     encrypt        = true
#   }
# }
