output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.app.id
}

output "public_ip" {
  description = "Elastic IP address associated with the app server"
  value       = aws_eip.app.public_ip
}

output "private_ip" {
  description = "Private IP address of the app server"
  value       = aws_instance.app.private_ip
}

output "instance_profile_name" {
  description = "Name of the IAM instance profile attached to the EC2 instance"
  value       = aws_iam_instance_profile.ec2_profile.name
}
