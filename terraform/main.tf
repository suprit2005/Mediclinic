# ==============================================================================
# Main Infrastructure Configuration
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Dynamic Data Source: Fetch Latest Official Ubuntu 22.04 LTS (Jammy) AMI
# ------------------------------------------------------------------------------
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical's official AWS Account ID

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

# ------------------------------------------------------------------------------
# 2. Automated SSH Key Pair Generation (Self-Contained IaC)
# ------------------------------------------------------------------------------
resource "tls_private_key" "ec2_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "generated_key" {
  key_name   = "${lower(var.project_name)}-${lower(var.environment)}-key"
  public_key = tls_private_key.ec2_key.public_key_openssh

  tags = {
    Name = "${lower(var.project_name)}-${lower(var.environment)}-key"
  }
}

# Automatically saves the private key locally for SSH / Ansible access
resource "local_file" "private_key_pem" {
  content         = tls_private_key.ec2_key.private_key_pem
  filename        = "${path.module}/mediclinic-key.pem"
  file_permission = "0400"
}

# ------------------------------------------------------------------------------
# 3. Security Group: Controlled Ingress & Egress
# ------------------------------------------------------------------------------
resource "aws_security_group" "mediclinic_sg" {
  name        = "${lower(var.project_name)}-${lower(var.environment)}-sg"
  description = "Security group for ${var.project_name} application server"

  # SSH Access
  ingress {
    description = "SSH administrative access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ssh_cidr
  }

  # Standard Web Traffic (Future Nginx reverse proxy endpoint)
  ingress {
    description = "HTTP web traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS secure web traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Application Direct Ports (Note: Temporary for development phase;
  # in production these will be routed internally behind an Nginx reverse proxy on 80/443)
  ingress {
    description = "Next.js Frontend direct port (Dev phase)"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Django REST Backend direct port (Dev phase)"
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound rule: Allow all outgoing traffic (package updates, docker pulls, etc.)
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${lower(var.project_name)}-${lower(var.environment)}-sg"
  }
}

# ------------------------------------------------------------------------------
# 4. EC2 Instance: Mediclinic Application Host Server
# ------------------------------------------------------------------------------
resource "aws_instance" "mediclinic_server" {
  ami                    = var.ami_id != "" ? var.ami_id : data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.generated_key.key_name
  vpc_security_group_ids = [aws_security_group.mediclinic_sg.id]

  # Root EBS Volume Configuration
  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = var.root_volume_type
    delete_on_termination = true
    encrypted             = true

    tags = {
      Name = "${lower(var.project_name)}-${lower(var.environment)}-root-volume"
    }
  }

  tags = {
    Name = "${lower(var.project_name)}-${lower(var.environment)}-server"
  }
}
