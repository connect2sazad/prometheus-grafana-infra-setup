# Common Role

Installs baseline packages required by the remaining roles.

## Applied to

- `role_monitoring`
- `role_web`

## Packages

Defined by `common_packages`:

- ca-certificates
- curl
- gnupg
- git
- unzip
- python3
- python3-pip

## Tasks

1. Refreshes the apt cache with a one-hour validity window.
2. Installs all configured common packages.

## Variables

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

## Usage

```yaml
- hosts: role_monitoring:role_web
  become: true
  roles:
    - common
```

## Verification

```bash
curl --version
git --version
python3 --version
```
