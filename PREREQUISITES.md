# Prerequisites

## Accounts and access

You need:

- An AWS account
- A GitLab account and project
- Permission to configure GitLab CI/CD variables and runners
- At least one existing Apache target EC2 instance
- Permission to edit target-server security groups and tags

## GitLab runner

A self-hosted runner must be registered with these tags:

```text
aws-runner
docker
self-hosted
```

The runner requires:

- Docker executor support
- Outbound HTTPS access
- Access to AWS APIs
- SSH reachability to monitoring and target EC2 public IP addresses
- Sufficient CPU, memory, and disk for Terraform, Ansible, and container image pulls

## AWS IAM permissions

For a lab, an administrative identity is simple but overly broad. Prefer a dedicated CI principal with permissions for:

- EC2 instances
- VPCs and subnets
- Internet gateways
- Route tables
- Security groups
- EC2 key pairs
- EC2 describe actions used by dynamic inventory

At minimum, the Ansible inventory needs EC2 describe permissions such as:

```text
ec2:DescribeInstances
ec2:DescribeTags
ec2:DescribeRegions
ec2:DescribeSecurityGroups
```

Terraform additionally needs create, update, and delete permissions for resources declared under `terraform/`.

## Existing target server requirements

Each target server must:

- Be an Ubuntu instance compatible with the configured `ubuntu` SSH user
- Be running
- Have a reachable public IP
- Run Apache as the `apache2` systemd service
- Allow SSH from the GitLab runner
- Allow ports `9100`, `9117`, and `8080` from the monitoring server public IP
- Have matching AWS tags for dynamic inventory

Required target tags:

```text
Monitoring=enabled
Environment=production
Role=web
ServerType=Web_Server
```

## Monitoring server tags

Terraform creates the monitoring server with tags similar to:

```text
Monitoring=enabled
Environment=production
Role=monitoring
ServerType=Monitoring_Server
```

## SSH keys

Use two key pairs:

1. Monitoring-server key pair
2. Target-server key pair

Generate a key pair where needed:

```bash
ssh-keygen -t ed25519 -C "gitlab-monitoring-deployment" -f monitoring_key
ssh-keygen -t ed25519 -C "gitlab-target-deployment" -f web_key
```

The monitoring public key content is supplied as:

```text
TF_VAR_ssh_public_key_monitoringserver
```

The corresponding private key is supplied as a GitLab **File** variable:

```text
SSH_PRIVATE_KEY_MONITORINGSERVER
```

The target private key is supplied as:

```text
SSH_PRIVATE_KEY_WEBSERVERS
```

Never commit private keys.

## Required GitLab variables

Create all variables listed in [PIPELINE.md](PIPELINE.md). Ensure SSH variables use the **File** type because the pipeline uses `cp "$VARIABLE" destination`.

## Local tools for optional validation

A contributor developing locally benefits from:

- Git
- Terraform
- Ansible
- Python 3
- AWS CLI
- Docker and Docker Compose
- `jq`
- `yamllint`
- `ansible-lint`

These tools are not required on the laptop when all work runs through GitLab CI/CD.

## Network ports

### Monitoring server

| Port | Service | Recommended source |
|---:|---|---|
| 22 | SSH | Administrator or runner CIDR only |
| 3000 | Grafana | Administrator/VPN/reverse proxy only |
| 9090 | Prometheus | Administrator/VPN only |
| 9093 | Alertmanager | Administrator/VPN only |
| 8080 | cAdvisor | Internal monitoring only |

### Target server

| Port | Service | Recommended source |
|---:|---|---|
| 22 | SSH | GitLab runner CIDR only |
| 9100 | Node Exporter | Monitoring server public IP `/32` |
| 9117 | Apache Exporter | Monitoring server public IP `/32` |
| 8080 | cAdvisor | Monitoring server public IP `/32` |

## Terraform inputs

Review `terraform/terraform.tfvars` before execution. In particular:

- AWS region
- VPC and subnet CIDRs
- Ubuntu AMI filter
- EC2 instance type
- ingress ports
- SSH source CIDR

The current sample uses an Ubuntu 26.04 AMI filter. Confirm availability in the configured region before running.
