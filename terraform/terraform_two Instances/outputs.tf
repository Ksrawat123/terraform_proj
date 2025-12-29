output "flask_public_ip" {
  description = "Flask backend public IP"
  value       = aws_instance.flask.public_ip
}

output "express_public_ip" {
  description = "Express frontend public IP"
  value       = aws_instance.express.public_ip
}