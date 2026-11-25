# Ansible Role: application_deploy

Ansible role for deploying the containerized **Mediclinic** healthcare platform onto an Ubuntu EC2 host using Docker Compose.

---

## Requirements

- Target host prepared by `server_setup` role (Docker Engine, Docker Compose plugin, and Git installed).
- Sudo/root privileges for the `ubuntu` user.
- Target deployment directory `/opt/mediclinic` with write permissions.

---

## Role Variables

Variables are configured in `ansible/group_vars/all.yml`:

| Variable | Default | Description |
|---|---|---|
| `git_repo_url` | `https://github.com/suprit2005/Mediclinic.git` | Public GitHub repository URL |
| `git_repo_branch` | `main` | Git branch to clone and deploy |
| `app_directory` | `/opt/mediclinic` | Path where repository is deployed |
| `django_secret_key` | Auto-generated string | Cryptographic key for Django |
| `django_debug` | `False` | Disables debug mode in cloud deployment |
| `db_name` / `db_user` / `db_password` | `mediclinic_db` / `mediclinic_user` / `mediclinic_pass` | PostgreSQL container credentials |
| `db_host` / `db_port` | `db` / `5432` | Internal Docker Compose network hostname & port |
| `redis_url` | `redis://redis:6379/0` | Internal Redis container broker endpoint |
| `superuser_email` | `admin@mediclinic.com` | Super Admin initial login ID |
| `superuser_password` | `Admin@123` | Super Admin initial password |

---

## Tasks Lifecycle

1. **Repository Synchronization**: Clones or pulls the latest source code from GitHub into `/opt/mediclinic`.
2. **Environment Generation**: Injects production `backend/.env` and `frontend/.env.local` from Jinja2 templates using dynamic host IP addresses for CORS and Allowed Hosts.
3. **Compose Validation**: Runs `docker compose config` to guarantee YAML validity.
4. **Image Build**: Runs `docker compose build` to package Django and Next.js container layers.
5. **Stack Launch**: Runs `docker compose up -d` across all 5 services (`db`, `redis`, `backend`, `celery_worker`, `frontend`).
6. **Database Migration**: Executes `python manage.py migrate --noinput` inside the running backend container.
7. **Idempotent Superuser**: Creates `admin@mediclinic.com` if absent; skips safely if already registered.
8. **Health Probes**: Validates HTTP status responses on ports `3000` (Frontend), `8000` (API), and `8000/admin/` (Django Admin).
9. **Verification Summary**: Outputs a structured deployment confirmation.

---

## Handlers

- `Restart Application Containers`: Executes `docker compose down && docker compose up -d`.
- `Restart Backend and Celery`: Restarts the API and task worker containers on configuration updates.
- `Restart Frontend`: Restarts the Next.js container on environment changes.
