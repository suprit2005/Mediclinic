# ==============================================================================
# Outputs
# ==============================================================================

output "instance_id" {
  description = "The unique AWS EC2 Instance ID"
  value       = aws_instance.mediclinic_server.id
}

output "public_ip" {
  description = "The public IPv4 address assigned to the EC2 instance"
  value       = aws_instance.mediclinic_server.public_ip
}

output "public_dns" {
  description = "The public DNS name assigned to the EC2 instance"
  value       = aws_instance.mediclinic_server.public_dns
}

output "security_group_id" {
  description = "The ID of the security group attached to the instance"
  value       = aws_security_group.mediclinic_sg.id
}

output "key_pair_name" {
  description = "Name of the generated AWS Key Pair"
  value       = aws_key_pair.generated_key.key_name
}

output "private_key_path" {
  description = "Local path to the generated private key file"
  value       = local_file.private_key_pem.filename
}

output "ssh_connection_command" {
  description = "Convenience SSH command to connect to the provisioned EC2 instance"
  value       = "ssh -i ${local_file.private_key_pem.filename} ubuntu@${aws_instance.mediclinic_server.public_ip}"
}

output "frontend_url" {
  description = "URL to access the Next.js frontend once deployed"
  value       = "http://${aws_instance.mediclinic_server.public_ip}:3000"
}

output "backend_api_url" {
  description = "URL to access the Django REST Framework API once deployed"
  value       = "http://${aws_instance.mediclinic_server.public_ip}:8000"
}
