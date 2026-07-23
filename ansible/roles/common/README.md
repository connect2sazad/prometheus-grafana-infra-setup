# Ansible Role: `common`

Installs the baseline operating-system packages required by later roles.

## Responsibilities

- Refresh the apt package cache.
- Install certificate, download, Git, archive, and Python utilities.

## Default Variables

```yaml
common_packages:
  - ca-certificates
  - curl
  - gnupg
  - git
  - unzip
  - python3
  - python3-pip
```

Override `common_packages` in inventory variables, group variables, or playbook variables when additional base packages are required.

## Usage

```yaml
- name: Configure base packages
  hosts: role_wordpress
  become: true

  roles:
    - role: common
```

## Idempotency

The apt cache uses a validity period, and packages are installed with `state: present`, so repeated runs should not reinstall unchanged packages.

## Dependencies

None.
