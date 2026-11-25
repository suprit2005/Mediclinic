# ==============================================================================
# Variables — Local Simulation Mode
# ==============================================================================

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "Mediclinic"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "Local-Dev"
}

variable "deploy_path" {
  description = "Absolute path to your Mediclinic project root on Windows (using forward slashes)"
  type        = string
  default     = "C:/Users/Suprit/OneDrive/Desktop/Mediclinic"
}

variable "frontend_port" {
  description = "Next.js frontend port"
  type        = number
  default     = 3000
}

variable "backend_port" {
  description = "Django backend port"
  type        = number
  default     = 8000
}

# Django Settings
variable "django_secret_key" {
  description = "Django SECRET_KEY"
  type        = string
  default     = "django-insecure-local-mediclinic-simulation-secret-key-2026"
}

variable "django_debug" {
  description = "Django DEBUG setting"
  type        = string
  default     = "True"
}

# PostgreSQL Settings
variable "db_name" {
  description = "PostgreSQL database name"
  type        = string
  default     = "mediclinic_db"
}

variable "db_user" {
  description = "PostgreSQL username"
  type        = string
  default     = "mediclinic_user"
}

variable "db_password" {
  description = "PostgreSQL password"
  type        = string
  default     = "mediclinic_pass"
  sensitive   = true
}

variable "db_host" {
  description = "PostgreSQL host (Docker service name)"
  type        = string
  default     = "db"
}

variable "db_port" {
  description = "PostgreSQL port"
  type        = string
  default     = "5432"
}

# Redis & Celery
variable "redis_url" {
  description = "Redis connection URL"
  type        = string
  default     = "redis://redis:6379/0"
}

variable "celery_broker_url" {
  description = "Celery broker URL (Redis)"
  type        = string
  default     = "redis://redis:6379/0"
}

variable "celery_result_backend" {
  description = "Celery result backend URL (Redis)"
  type        = string
  default     = "redis://redis:6379/0"
}

# Stripe (Test Keys)
variable "stripe_secret_key" {
  description = "Stripe secret key"
  type        = string
  default     = "sk_test_dummy_local"
  sensitive   = true
}

variable "stripe_publishable_key" {
  description = "Stripe publishable key"
  type        = string
  default     = "pk_test_dummy_local"
}

variable "stripe_webhook_secret" {
  description = "Stripe webhook secret"
  type        = string
  default     = "whsec_dummy_local"
  sensitive   = true
}
