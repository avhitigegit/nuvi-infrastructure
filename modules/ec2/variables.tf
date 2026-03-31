variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
}

variable "ami_id" {
  description = "Amazon Linux 2023 AMI ID — update per region. Find current ID at: https://aws.amazon.com/amazon-linux-ami/"
  type        = string
  # REPLACE: e.g. ami-0f58b397bc5c1f2e8 (ap-south-1, Amazon Linux 2023, as of late 2024 — verify current value)
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "public_subnet_id" {
  description = "ID of the public subnet to launch the instance into"
  type        = string
}

variable "ec2_security_group_id" {
  description = "ID of the EC2 security group"
  type        = string
}

variable "key_name" {
  description = "Name of the EC2 key pair for SSH access — must already exist in AWS"
  type        = string
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB"
  type        = number
  default     = 20
}
