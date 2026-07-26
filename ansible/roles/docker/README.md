# Docker Role

Installs and validates Docker Engine and Docker Compose v2 from Ubuntu repositories.

## Applied to

- Monitoring server
- Target web servers

## Variables

```yaml
docker_user: ubuntu
docker_packages:
  - docker.io
  - docker-compose-v2
```

## Tasks

- Installs Docker packages
- Enables and starts the Docker service
- Adds the deployment user to the `docker` group
- Verifies Docker and Docker Compose versions
- Restarts Docker through a handler when package installation changes

## Dependencies

- Ubuntu apt repositories
- Privilege escalation

## Usage

```yaml
roles:
  - docker
```

## Verification

```bash
sudo systemctl status docker
docker --version
docker compose version
```

## Notes

Group membership changes apply to new login sessions. Ansible tasks use privilege escalation, so deployment does not depend on an interactive re-login.
