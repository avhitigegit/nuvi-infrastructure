# =============================================================================
# VPC MODULE — nuvi
# Creates VPC, subnets, internet gateway, route tables, and security groups
# =============================================================================

# -----------------------------------------------------------------------------
# VPC
# -----------------------------------------------------------------------------
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = "nuvi-${var.environment}-vpc"
    Project     = "nuvi"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# Internet Gateway
# -----------------------------------------------------------------------------
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "nuvi-${var.environment}-igw"
    Project     = "nuvi"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# Public Subnets
# -----------------------------------------------------------------------------
resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name        = "nuvi-${var.environment}-public-subnet-${count.index + 1}"
    Project     = "nuvi"
    Environment = var.environment
    Tier        = "public"
  }
}

# -----------------------------------------------------------------------------
# Private Subnets
# -----------------------------------------------------------------------------
resource "aws_subnet" "private" {
  count = length(var.private_subnet_cidrs)

  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name        = "nuvi-${var.environment}-private-subnet-${count.index + 1}"
    Project     = "nuvi"
    Environment = var.environment
    Tier        = "private"
  }
}

# -----------------------------------------------------------------------------
# Public Route Table — routes internet-bound traffic via IGW
# -----------------------------------------------------------------------------
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name        = "nuvi-${var.environment}-public-rt"
    Project     = "nuvi"
    Environment = var.environment
  }
}

resource "aws_route_table_association" "public" {
  count = length(aws_subnet.public)

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# -----------------------------------------------------------------------------
# Security Group — EC2 App Server
# -----------------------------------------------------------------------------
resource "aws_security_group" "ec2_sg" {
  name        = "nuvi-${var.environment}-ec2-sg"
  description = "Security group for NUVI EC2 app server"
  vpc_id      = aws_vpc.main.id

  # TODO (production): Restrict SSH to your office/VPN IP instead of 0.0.0.0/0
  ingress {
    description = "SSH — restrict to your IP in prod"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # REPLACE: use your actual IP, e.g. ["203.0.113.10/32"]
  }

  ingress {
    description = "Spring Boot application port"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "nuvi-${var.environment}-ec2-sg"
    Project     = "nuvi"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# Security Group — RDS MySQL (accessible only from EC2)
# -----------------------------------------------------------------------------
resource "aws_security_group" "rds_sg" {
  name        = "nuvi-${var.environment}-rds-sg"
  description = "Security group for NUVI RDS MySQL — allow access from EC2 only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "MySQL from EC2 security group"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_sg.id]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "nuvi-${var.environment}-rds-sg"
    Project     = "nuvi"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# Security Group — ElastiCache Redis (accessible only from EC2)
# -----------------------------------------------------------------------------
resource "aws_security_group" "elasticache_sg" {
  name        = "nuvi-${var.environment}-elasticache-sg"
  description = "Security group for NUVI ElastiCache Redis — allow access from EC2 only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Redis from EC2 security group"
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_sg.id]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "nuvi-${var.environment}-elasticache-sg"
    Project     = "nuvi"
    Environment = var.environment
  }
}
