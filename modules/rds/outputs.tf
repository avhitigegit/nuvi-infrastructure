output "db_endpoint" {
  description = "Full connection endpoint for the RDS instance (host:port)"
  value       = aws_db_instance.mysql.endpoint
}

output "db_host" {
  description = "Hostname of the RDS instance (without port)"
  value       = aws_db_instance.mysql.address
}

output "db_port" {
  description = "Port the RDS instance is listening on"
  value       = aws_db_instance.mysql.port
}

output "db_name" {
  description = "Name of the default database"
  value       = aws_db_instance.mysql.db_name
}
