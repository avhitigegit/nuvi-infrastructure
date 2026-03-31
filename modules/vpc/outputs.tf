output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "ec2_security_group_id" {
  description = "ID of the EC2 app server security group"
  value       = aws_security_group.ec2_sg.id
}

output "rds_security_group_id" {
  description = "ID of the RDS MySQL security group"
  value       = aws_security_group.rds_sg.id
}

output "elasticache_security_group_id" {
  description = "ID of the ElastiCache Redis security group"
  value       = aws_security_group.elasticache_sg.id
}
