# ==============================================================================
# Terraform Variables Configuration (Custom Values)
# ==============================================================================

# Target AWS Region (Mumbai)
aws_region    = "ap-south-1"

# Environment and Project metadata
project_name  = "Mediclinic"
environment   = "Dev"

# EC2 Compute Configuration
# t3.small: 2 vCPU, 2GB RAM (smoothly runs Next.js, Django, Celery, Redis, Postgres without OOM)
instance_type = "t3.small"

# Key pair name prefix managed automatically by Terraform
key_name      = "mediclinic-key"

# Storage configuration (Free Tier covers up to 30 GB; 25 GB gives Docker ample headroom)
root_volume_size = 25
root_volume_type = "gp3"

# SSH access restriction:
# Best practice: Replace "0.0.0.0/0" with your own public IP, e.g. ["203.0.113.25/32"]
# Find your IP easily via: curl ifconfig.me
allowed_ssh_cidr = ["0.0.0.0/0"]
