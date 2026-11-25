# Ansible Automation for Mediclinic Infrastructure & Application Deployment

Enterprise configuration management and continuous deployment for the **Mediclinic** healthcare platform on AWS EC2 using **Ansible**.

---

## 1. Project Context & Pipeline Workflow

This automation spans **Phase 3 (Server Provisioning & Docker Setup)** and **Phase 4 (Application Deployment & Health Verification)**:

```
┌────────────────────────┐      ┌────────────────────────┐      ┌────────────────────────┐
│   Phase 2: Terraform   │ ──►  │  Phase 3: server_setup │ ──►  │Phase 4: application_   │
│                        │      │                        │      │        deploy          │
│ - Provisions EC2       │      │ - Updates Ubuntu OS    │      │ - Clones Git Repo      │
│ - Security Group Rules │      │ - Installs Docker & CE │      │ - Renders Cloud .env   │
│ - 4096-bit RSA Keypair │      │ - Installs Compose CLI │      │ - docker compose build │
│ - Outputs Public IP    │      │ - Sets 'ubuntu' Group  │      │ - docker compose up -d │
│                        │      │ - Creates /opt/clinic  │      │ - Django Migrations    │
│                        │      │                        │      │ - Creates Superuser    │
│                        │      │                        │      │ - Health Probes (:3000)│
└────────────────────────┘      └────────────────────────┘      └────────────────────────┘
```

---

## 2. Directory Structure

```
ansible/
│
├── inventory.ini               # Host inventory with EC2 IP & private key path
├── ansible.cfg                 # Global Ansible config (SSH optimizations, defaults)
├── playbook.yml                # Master site playbook orchestrating both roles
├── group_vars/
│   └── all.yml                 # Variables (system packages, git repo, secrets, DB/Redis, Django)
│
├── roles/
│   ├── server_setup/           # Phase 3: Server preparation & Docker environment
│   │   ├── tasks/
│   │   │   └── main.yml        # Tasks (apt update, docker install, permissions, verification)
│   │   ├── handlers/
│   │   │   └── main.yml        # Service restart handlers (Docker, Containerd)
│   │   └── README.md           # Role-specific documentation
│   │
│   └── application_deploy/     # Phase 4: Application clone, build, run, migrate & test
│       ├── tasks/
│       │   └── main.yml        # Tasks (git clone, template env, compose up, migrate, superuser, probe)
│       ├── templates/
│       │   ├── backend.env.j2       # Production Django & DB environment template
│       │   └── frontend.env.local.j2# Production Next.js API URL template
│       ├── handlers/
│       │   └── main.yml        # Container restart handlers (stack, backend, frontend)
│       └── README.md           # Role-specific documentation
│
└── README.md                   # Complete execution, verification & output guide
```

---

## 3. Configuration Step-by-Step

### Step A: Populate Inventory with Terraform Output

Retrieve the public IP from Terraform:
```bash
cd ../terraform
terraform output -raw public_ip
```

Open `ansible/inventory.ini` and replace `<EC2_PUBLIC_IP>` with your instance's IP:
```ini
[mediclinic_server]
13.233.120.45 ansible_user=ubuntu ansible_ssh_private_key_file=../terraform/mediclinic-key.pem
```

Ensure SSH key permissions are secure:
```bash
# On Linux/macOS or WSL:
chmod 400 ../terraform/mediclinic-key.pem
```

---

## 4. Execution Commands

From the `ansible/` directory:

### Step 1: Verify Inventory Syntax
```bash
ansible-inventory --list -y
```

### Step 2: Test SSH Connectivity (Ping Test)
Verifies network reachability, SSH key authentication, and remote Python interpreter:
```bash
ansible all -m ping
```

**Expected Successful Output:**
```json
13.233.120.45 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3"
    },
    "changed": false,
    "ping": "pong"
}
```

### Step 3: Run the Full Deployment Playbook (Phase 3 + Phase 4)
```bash
ansible-playbook playbook.yml
```

### Optional: Run Specific Roles via Tags

If the server is already configured and you only want to redeploy the application:
```bash
ansible-playbook playbook.yml --tags "deploy"
```

If you only want to run server setup:
```bash
ansible-playbook playbook.yml --tags "setup"
```

---

## 5. Expected Playbook Output

```yaml
PLAY [Configure AWS EC2 and Deploy Mediclinic Application] **************************************

TASK [Gathering Facts] **************************************************************************
ok: [13.233.120.45]

TASK [Verify connection and host information] ***************************************************
ok: [13.233.120.45] => {
    "msg": "Connected to 13.233.120.45 running Ubuntu 22.04 (x86_64)"
}

TASK [server_setup : Update apt package index cache] ********************************************
ok: [13.233.120.45]

TASK [server_setup : Install required core system utilities] ************************************
ok: [13.233.120.45]

TASK [server_setup : Configure official Docker APT repository] **********************************
ok: [13.233.120.45]

TASK [server_setup : Install Docker CE, CLI, Containerd, and Compose plugin] ********************
ok: [13.233.120.45]

TASK [server_setup : Ensure Docker and Containerd services are enabled and running] *************
ok: [13.233.120.45]

TASK [server_setup : Create application deployment directory (/opt/mediclinic)] *****************
ok: [13.233.120.45]

TASK [server_setup : Display Phase 3 Server Verification Results] *******************************
ok: [13.233.120.45] => {
    "msg": [
        "==================== PHASE 3 VERIFICATION SUMMARY ====================",
        "Target Host        : 13.233.120.45",
        "Operating System   : Ubuntu 22.04 (jammy)",
        "Docker Engine      : Docker version 27.x.x",
        "Docker Compose     : Docker Compose version v2.x.x",
        "Git Version        : git version 2.34.1",
        "Status             : READY FOR PHASE 4 DEPLOYMENT",
        "======================================================================="
    ]
}

TASK [application_deploy : Clone or update Mediclinic repository from GitHub] *******************
changed: [13.233.120.45]

TASK [application_deploy : Render backend production environment file (.env)] ******************
changed: [13.233.120.45]

TASK [application_deploy : Render frontend production environment file (.env.local)] ***********
changed: [13.233.120.45]

TASK [application_deploy : Validate Docker Compose configuration] *******************************
ok: [13.233.120.45]

TASK [application_deploy : Build Docker images for application services] ************************
changed: [13.233.120.45]

TASK [application_deploy : Start Mediclinic container stack via Docker Compose] *****************
changed: [13.233.120.45]

TASK [application_deploy : Wait for PostgreSQL database container to become healthy and accepting connections] ***
ok: [13.233.120.45]

TASK [application_deploy : Execute Django database migrations] **********************************
changed: [13.233.120.45]

TASK [application_deploy : Create default Django superuser idempotently] ************************
changed: [13.233.120.45]

TASK [application_deploy : Wait for Next.js frontend port 3000 to accept connections] **********
ok: [13.233.120.45]

TASK [application_deploy : Wait for Django backend port 8000 to accept connections] ************
ok: [13.233.120.45]

TASK [application_deploy : Probe Frontend HTTP service status] **********************************
ok: [13.233.120.45]

TASK [application_deploy : Probe Backend HTTP service status] ***********************************
ok: [13.233.120.45]

TASK [application_deploy : Display Phase 4 Application Deployment Summary] **********************
ok: [13.233.120.45] => {
    "msg": [
        "==================================================================",
        "          PHASE 4: MEDICLINIC APPLICATION DEPLOYMENT SUMMARY       ",
        "==================================================================",
        "Target Server       : 13.233.120.45",
        "Repository          : https://github.com/suprit2005/Mediclinic (main)",
        "App Directory       : /opt/mediclinic",
        "Frontend Endpoint   : http://13.233.120.45:3000 (HTTP 200)",
        "Backend API Endpoint: http://13.233.120.45:8000 (HTTP 200)",
        "Django Admin Portal : http://13.233.120.45:8000/admin/",
        "Default Superuser   : admin@mediclinic.com / Admin@123",
        "Active Containers   : mediclinic_frontend, mediclinic_backend, mediclinic_celery_worker, mediclinic_db, mediclinic_redis",
        "Deployment Status   : SUCCESSFUL & OPERATIONAL",
        "=================================================================="
    ]
}

PLAY RECAP **************************************************************************************
13.233.120.45              : ok=28   changed=7    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

---

## 6. Verification and Testing

### 1. Browser Verification
Open these URLs in your web browser:
- **Frontend Web App:** `http://<EC2_PUBLIC_IP>:3000`
- **Backend API Root / Docs:** `http://<EC2_PUBLIC_IP>:8000`
- **Django Admin Console:** `http://<EC2_PUBLIC_IP>:8000/admin/`
  - *Login Credentials:* `admin@mediclinic.com` / `Admin@123`

### 2. Direct CLI Health Verification
```bash
# Frontend probe
curl -I http://<EC2_PUBLIC_IP>:3000

# Backend probe
curl -I http://<EC2_PUBLIC_IP>:8000/admin/login/
```

### 3. Server-Side Inspection
SSH into the EC2 instance to view running containers:
```bash
ssh -i ../terraform/mediclinic-key.pem ubuntu@<EC2_PUBLIC_IP>
cd /opt/mediclinic
docker compose ps
docker compose logs backend --tail 20
```

---

## 7. Scope Boundaries (Phase 4 vs Phase 5)

> **Important Architecture Note:**
> In Phase 4, the application is deployed directly on its native container ports (`:3000` for Next.js, `:8000` for Django).
> **Production hardening (Nginx Reverse Proxy, Custom Domain, SSL/TLS Let's Encrypt certificates, Port 80/443 redirection, and GitHub Actions CI/CD pipelines) is intentionally scoped for Phase 5.**
