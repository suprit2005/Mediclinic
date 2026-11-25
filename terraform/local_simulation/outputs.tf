# ==============================================================================
# Outputs — Local Simulation Mode
# Mirrors the outputs that the AWS Terraform config produces for EC2
# ==============================================================================

output "deployment_mode" {
  description = "Current deployment mode"
  value       = "LOCAL SIMULATION (localhost)"
}

output "project_name" {
  description = "Project name"
  value       = var.project_name
}

output "environment" {
  description = "Deployment environment"
  value       = var.environment
}

output "frontend_url" {
  description = "Mediclinic Frontend Application URL"
  value       = "http://localhost:${var.frontend_port}"
}

output "backend_url" {
  description = "Mediclinic Backend API URL"
  value       = "http://localhost:${var.backend_port}"
}

output "admin_url" {
  description = "Django Admin Panel URL"
  value       = "http://localhost:${var.backend_port}/admin/"
}

output "superuser_credentials" {
  description = "Default Django Admin credentials"
  value       = "admin@mediclinic.com / Admin@123"
}

output "backend_env_path" {
  description = "Path to the generated backend .env file"
  value       = "${var.deploy_path}/backend/.env"
}

output "frontend_env_path" {
  description = "Path to the generated frontend .env.local file"
  value       = "${var.deploy_path}/frontend/.env.local"
}

output "ansible_inventory_path" {
  description = "Path to the auto-generated Ansible local inventory file"
  value       = "${path.module}/../../ansible/inventory_local.ini"
}

output "next_step" {
  description = "What to do after terraform apply"
  value       = "cd ../../ansible && wsl ansible-playbook -i inventory_local.ini playbook_local.yml"
}
