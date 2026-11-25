# Ansible Role: server_setup

Ansible role for configuring an Ubuntu server with the official Docker Engine, Docker Compose plugin, Git, and non-root Docker execution permissions.

---

## Requirements

- Target OS: Ubuntu 22.04 LTS or Ubuntu 24.04 LTS
- Python 3 on target host (standard on Ubuntu cloud AMIs)
- Sudo/root privileges

---

## Role Variables

Variables are defined in `ansible/group_vars/all.yml`:

| Variable | Default | Description |
|---|---|---|
| `app_directory` | `/opt/mediclinic` | Path to target deployment directory |
| `app_user` | `ubuntu` | Non-root user added to the `docker` group |
| `app_group` | `ubuntu` | Group ownership for application directory |
| `system_packages` | `[curl, wget, git, unzip, ca-certificates, gnupg, software-properties-common, lsb-release]` | Base utility packages |
| `docker_packages` | `[docker-ce, docker-ce-cli, containerd.io, docker-buildx-plugin, docker-compose-plugin]` | Official Docker packages |
| `docker_gpg_url` | `https://download.docker.com/linux/ubuntu/gpg` | Official Docker GPG key URL |

---

## Tasks Lifecycle

1. **System Upgrade**: Updates apt package cache and performs dist-upgrade.
2. **Utilities**: Installs core utilities (`curl`, `wget`, `git`, `unzip`, etc.).
3. **Docker Repository**: Adds official Docker ASCII key and Ubuntu repository.
4. **Docker Installation**: Installs Docker CE, CLI, and Compose plugin.
5. **Permissions**: Adds `ubuntu` user to the `docker` group for passwordless access.
6. **Directory Preparation**: Creates `/opt/mediclinic` owned by `ubuntu:ubuntu`.
7. **Verification**: Verifies versions and tests non-root `docker ps` execution.

---

## Handlers

- `Restart Docker`: Triggered when Docker packages or repository configurations change.
- `Restart Containerd`: Triggered when containerd updates.
- `Reload Systemd`: Triggered on systemd daemon updates.
