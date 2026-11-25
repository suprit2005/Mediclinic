# Mediclinic — Local Simulation Mode: Terraform Variable Overrides

project_name  = "Mediclinic"
environment   = "Local-Dev"
deploy_path   = "C:/Users/Suprit/OneDrive/Desktop/Mediclinic"
frontend_port = 3000
backend_port  = 8000

# Django
django_secret_key = "django-insecure-local-mediclinic-simulation-secret-key-2026"
django_debug      = "True"

# PostgreSQL
db_name     = "mediclinic_db"
db_user     = "mediclinic_user"
db_password = "mediclinic_pass"
db_host     = "db"
db_port     = "5432"

# Redis & Celery
redis_url             = "redis://redis:6379/0"
celery_broker_url     = "redis://redis:6379/0"
celery_result_backend = "redis://redis:6379/0"

# Stripe (Test/Dummy)
stripe_secret_key     = "sk_test_dummy_local"
stripe_publishable_key = "pk_test_dummy_local"
stripe_webhook_secret = "whsec_dummy_local"
