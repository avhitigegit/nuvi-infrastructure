# Replace REPLACE_WITH_ACCOUNT_ID with your AWS account ID before running terraform init
# Example: bucket = "nuvi-terraform-state-123456789012"
terraform {
  backend "s3" {
    bucket         = "nuvi-terraform-state-REPLACE_WITH_ACCOUNT_ID" # REPLACE: your 12-digit AWS account ID
    key            = "staging/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "nuvi-terraform-locks"
    encrypt        = true
  }
}
