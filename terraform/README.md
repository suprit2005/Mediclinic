# Terraform Infrastructure for Mediclinic

Automated AWS infrastructure provisioning using **Terraform (Infrastructure as Code)** for the **Mediclinic** containerized healthcare platform.

Target AWS Region: **Mumbai (`ap-south-1`)**

---

## 1. Architecture Overview

```
                                      AWS Cloud (ap-south-1 Mumbai)
┌────────────────────────────────────────────────────────────────────────────────────────┐
│  Default VPC                                                                           │
│                                                                                        │
│   Security Group: mediclinic-dev-sg                                                    │
│   ┌────────────────────────────────────────────────────────────────────────────────┐   │
│   │  Ingress Rules:                                                                │   │
│   │    - 22   (SSH Management)                                                     │   │
│   │    - 80   (HTTP Web Traffic)                                                   │   │
│   │    - 443  (HTTPS Secure Web)                                                   │   │
│   │    - 3000 (Next.js Frontend)                                                   │   │
│   │    - 8000 (Django REST API)                                                    │   │
│   │  Egress Rule:                                                                  │   │
│   │    - All Outbound Traffic (0.0.0.0/0)                                          │   │
│   │                                                                                │   │
│   │   EC2 Instance: mediclinic-dev-server                                          │   │
│   │   ┌────────────────────────────────────────────────────────────────────────┐   │   │
│   │   │  OS: Ubuntu 22.04 LTS (Canonical Jammy 64-bit x86)                     │   │   │
│   │   │  Instance Type: t3.micro (Modern generation, burstable performance)    │   │   │
│   │   │  Storage: 25 GB gp3 Encrypted EBS Volume                               │   │   │
│   │   │  Tags: Project=Mediclinic, Environment=Dev, ManagedBy=Terraform        │   │   │
│   │   └────────────────────────────────────────────────────────────────────────┘   │   │
│   └────────────────────────────────────────────────────────────────────────────────┘   │
└────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Directory Structure

```
terraform/
│
├── versions.tf          # Terraform binary & AWS provider version constraints
├── provider.tf          # AWS provider configuration & global resource tagging
├── variables.tf         # Parameter definitions, type constraints, and defaults
├── outputs.tf           # Values exposed after deployment (IP, DNS, SSH, URLs)
├── main.tf              # Resource definitions (AMI lookup, Security Group, EC2)
├── terraform.tfvars     # Environment-specific configuration values
├── .gitignore           # Ignores local state files, cache, and secrets
└── README.md            # Complete documentation, deployment & verification steps
```

---

## 3. Resource Specifications

1. **Ubuntu AMI Dynamic Lookup (`data.aws_ami.ubuntu`)**:
   - Queries Canonical's official owner ID (`099720109477`) for the latest stable `ubuntu-jammy-22.04-amd64-server-*` image.
   - Eliminates hardcoded, region-dependent AMI IDs that become stale.

2. **Automated SSH Key Pair (`tls_private_key` + `aws_key_pair` + `local_file`)**:
   - Automatically generates a 4096-bit RSA key pair via Terraform.
   - Saves `mediclinic-key.pem` directly inside the `terraform/` folder with `0400` permissions.
   - Makes the infrastructure 100% self-contained without needing manual AWS Console key creation.

3. **Security Group (`aws_security_group.mediclinic_sg`)**:
   - **Port 22 (SSH)**: Ingress for administrative management. Can be restricted to your own IP (`["YOUR_IP/32"]`).
   - **Port 80 (HTTP) & Port 443 (HTTPS)**: Standard web ingress (target for future Nginx reverse proxy).
   - **Port 3000 & 8000**: Next.js and Django direct access ports for the initial development phase. *(Note: in production, these will be hidden behind Nginx on ports 80/443).*
   - **All Outbound**: Egress allowed for package downloads, apt updates, and docker registries.

4. **EC2 Instance (`aws_instance.mediclinic_server`)**:
   - `t3.micro` compute instance (newer generation, better performance in `ap-south-1`).
   - Attached to the Security Group and generated SSH key pair.
   - 25 GB `gp3` root EBS block device with disk encryption enabled (giving Docker ample image cache room).
   - Tags applied consistently to instance and storage volumes.

---

## 4. Prerequisites (Before Running Terraform)

### A. Install Terraform
Ensure Terraform CLI $\ge$ 1.5.0 is installed:
```bash
terraform version
```

### B. Configure AWS CLI & Credentials
Configure your AWS credentials with access to the `ap-south-1` region:
```bash
aws configure
# AWS Access Key ID: AKIA...
# AWS Secret Access Key: ...
# Default region name: ap-south-1
# Default output format: json
```
Verify authentication:
```bash
aws sts get-caller-identity
```

*(Note: No manual key pair creation is needed — Terraform automatically generates `mediclinic-key.pem`).*
chmod 400 mediclinic-key.pem
```

---

## 5. Deployment Commands

Navigate to the `terraform/` directory:
```bash
cd terraform
```

### Step 1: Initialize Working Directory
Downloads the AWS provider plugin and initializes the backend:
```bash
terraform init
```

### Step 2: Validate Syntax and Format
```bash
terraform fmt
terraform validate
```

### Step 3: Review Execution Plan
Inspect the 2 resources to be created (Security Group and EC2 Instance) without making changes:
```bash
terraform plan
```

### Step 4: Provision Infrastructure
Deploy resources to AWS:
```bash
terraform apply
# Type 'yes' when prompted to confirm
```

Upon completion, Terraform outputs:
- `instance_id`
- `public_ip`
- `public_dns`
- `security_group_id`
- `ssh_connection_command`

---

## 6. Verification Commands

Once `terraform apply` finishes:

1. **Verify State and Outputs**:
   ```bash
   terraform output
   ```

2. **Test SSH Reachability**:
   ```bash
   ssh -i path/to/mediclinic-key.pem ubuntu@<PUBLIC_IP>
   ```

3. **Verify via AWS CLI**:
   ```bash
   aws ec2 describe-instances \
     --region ap-south-1 \
     --instance-ids $(terraform output -raw instance_id) \
     --query 'Reservations[0].Instances[0].[InstanceId,State.Name,PublicIpAddress]' \
     --output table
   ```

---

## 7. Teardown / Destruction

When finished or tearing down infrastructure to avoid unwanted cloud charges:
```bash
terraform destroy
# Type 'yes' when prompted to confirm
```
All resources (EC2 instance, security group, and attached EBS volumes) will be deleted cleanly.
