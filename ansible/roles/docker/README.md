# Ansible Role: `docker`

Installs and configures Docker Engine and Docker Compose on the Ubuntu host.

## Responsibilities

- Install `docker.io`.
- Install the Docker Compose v2 plugin.
- Start and enable the Docker service.
- Add the deployment user to the `docker` group.
- Verify and display Docker and Compose versions.

## Default Variables

```yaml
docker_user: ubuntu

docker_packages:
  - docker.io
  - docker-compose-v2
```

## Usage

```yaml
- name: Install Docker
  hosts: role_wordpress
  become: true

  roles:
    - role: docker
```

## Handler

Package changes notify the `Restart Docker` handler.

## Important Note

Group membership changes apply to new login sessions. Ansible tasks in this project use privilege escalation, so deployment does not depend on the current SSH session reloading group membership.

## Dependencies

The `common` role should normally run first so required base packages are available.
