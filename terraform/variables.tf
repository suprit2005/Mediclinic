# ==============================================================================
# Input Variables
# ==============================================================================

variable "aws_region" {
  description = "AWS deployment region (default: Mumbai)"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Name of the project used for naming and tagging"
  type        = string
  default     = "Mediclinic"
}

variable "environment" {
  description = "Target deployment environment (e.g., Dev, Staging, Prod)"
  type        = string
  default     = "Dev"
}

variable "instance_type" {
  description = "EC2 instance type (t3.micro is AWS Free Tier eligible in modern regions with better performance)"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Name for the generated AWS EC2 Key Pair"
  type        = string
  default     = "mediclinic-key"
}

variable "ami_id" {
  description = "Optional custom Ubuntu AMI ID. Leave empty to dynamically query the latest official Ubuntu 22.04 LTS AMI."
  type        = string
  default     = ""
}

variable "allowed_ssh_cidr" {
  description = "CIDR block permitted for SSH access (port 22). Default is 0.0.0.0/0; restrict to your own IP for production."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "root_volume_size" {
  description = "Root EBS storage volume size in GB (Free tier covers up to 30 GB; 25 GB allows ample Docker image caching)"
  type        = number
  default     = 25
}

variable "root_volume_type" {
  description = "Root EBS storage volume type"
  type        = string
  default     = "gp3"
}
