output "public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.flask_ec2.public_ip
}

output "public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = aws_instance.flask_ec2.public_dns
}

output "flask_app_url" {
  description = "URL to access the Flask application"
  value       = "http://${aws_instance.flask_ec2.public_ip}:5000"
}

output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.flask_ec2.id
}
