# =============================================================================
# EC2 MODULE — nuvi
# Creates IAM role, instance profile, EC2 instance, and Elastic IP
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Role for EC2 — allows SSM Parameter Store access (least privilege)
# -----------------------------------------------------------------------------
resource "aws_iam_role" "ec2_role" {
  name = "nuvi-${var.environment}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name        = "nuvi-${var.environment}-ec2-role"
    Project     = "nuvi"
    Environment = var.environment
  }
}

# AmazonSSMManagedInstanceCore enables SSM Session Manager + Parameter Store read access
resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "nuvi-${var.environment}-ec2-profile"
  role = aws_iam_role.ec2_role.name

  tags = {
    Name        = "nuvi-${var.environment}-ec2-profile"
    Project     = "nuvi"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# EC2 Instance — Spring Boot application server
# -----------------------------------------------------------------------------
resource "aws_instance" "app" {
  ami                    = var.ami_id # REPLACE: use current Amazon Linux 2023 AMI for ap-south-1
  instance_type          = var.instance_type
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [var.ec2_security_group_id]
  key_name               = var.key_name
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true
  }

  # ---------------------------------------------------------------------------
  # User data — installs Java 17 (Amazon Corretto) on first boot
  # NOTE: Do NOT embed secrets here. Load all environment variables (DB URL,
  # Redis URL, IAM credentials) from AWS SSM Parameter Store at startup.
  # Example in your app startup script:
  #   DB_URL=$(aws ssm get-parameter --name /nuvi/dev/db_url --with-decryption --query Parameter.Value --output text)
  # ---------------------------------------------------------------------------
  user_data = <<-EOF
    #!/bin/bash
    set -euo pipefail

    # Update system packages
    yum update -y

    # Install Java 17 (Amazon Corretto) — available on Amazon Linux 2023 via yum
    yum install -y java-17-amazon-corretto

    # Verify installation
    java -version

    # Create application directory
    mkdir -p /opt/nuvi
    chown ec2-user:ec2-user /opt/nuvi

    # NOTE: Load application environment variables from SSM Parameter Store.
    # Do not hardcode DB passwords, Redis tokens, or IAM keys here.
    # Retrieve them in your systemd service or startup script, e.g.:
    #   /usr/local/bin/nuvi-start.sh
  EOF

  tags = {
    Name        = "nuvi-${var.environment}-app-server"
    Project     = "nuvi"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# Elastic IP — static public IP for the app server
# -----------------------------------------------------------------------------
resource "aws_eip" "app" {
  instance = aws_instance.app.id
  domain   = "vpc"

  tags = {
    Name        = "nuvi-${var.environment}-eip"
    Project     = "nuvi"
    Environment = var.environment
  }
}
