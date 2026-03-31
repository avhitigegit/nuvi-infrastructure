# =============================================================================
# CLOUDWATCH MODULE — nuvi
# Creates CloudWatch log group for application logs
# =============================================================================

resource "aws_cloudwatch_log_group" "app" {
  name              = "/nuvi/${var.environment}/app"
  retention_in_days = var.log_retention_days

  tags = {
    Name        = "/nuvi/${var.environment}/app"
    Project     = "nuvi"
    Environment = var.environment
  }
}
