# AWS Prometheus, Alertmanager and Grafana Automation

Project URL: https://roadmap.sh/projects/monitoring

> **Viewing this project on GitHub?** The primary repository and live CI/CD pipeline are maintained on GitLab: **[Open the GitLab project](https://gitlab.com/connect2sazad/prometheus-grafana-infra-setup)**.

A portfolio-grade monitoring platform built with **Terraform, Ansible, Docker, Prometheus, Alertmanager, Grafana, Node Exporter, Apache Exporter, cAdvisor, AWS, and GitLab CI/CD**.

The pipeline creates the monitoring-server infrastructure, discovers tagged EC2 instances dynamically, installs Docker, deploys exporters to target servers, deploys the monitoring stack, provisions Grafana data sources and dashboards, validates service health, and supports manual infrastructure destruction.

![Architecture overview](docs/images/architecture-overview.png)

## What this project deploys

### Monitoring server

- Prometheus on port `9090`
- Alertmanager on port `9093`
- Grafana on port `3000`
- cAdvisor on port `8080`

### Existing target web servers

- Node Exporter on port `9100`
- Apache Exporter on port `9117`
- cAdvisor on port `8080`
- Existing Apache HTTP Server remains unchanged except for enabling a local `server-status` endpoint

> This repository's Terraform code creates the **monitoring server only**. The target web servers must already exist and must be tagged correctly for the AWS dynamic inventory.

## Highlights

- Terraform-managed AWS VPC, subnets, routing, security group, key pair, and monitoring EC2 instance
- AWS EC2 dynamic inventory using the `amazon.aws.aws_ec2` plugin
- Group-specific SSH keys for monitoring and target servers
- Reusable Ansible roles with Docker Compose templates and health checks
- Prometheus configuration generated dynamically from inventory
- Prometheus alert rules validated with `promtool`
- Alertmanager configuration validated with `amtool`
- Grafana administrator credentials supplied through protected GitLab CI/CD variables
- Grafana Prometheus data source and dashboards provisioned automatically
- cAdvisor monitoring for Docker containers on all Docker hosts
- GitLab secret detection, Terraform validation, Ansible connectivity tests, and deployment stages

## Architecture at a glance

```text
GitLab CI/CD
     |
     +-- Terraform --> AWS monitoring VPC + monitoring EC2
     |
     +-- AWS dynamic inventory
     |
     +-- Ansible
          |
          +-- Monitoring EC2
          |    +-- Docker
          |    +-- Prometheus
          |    +-- Alertmanager
          |    +-- Grafana
          |    +-- cAdvisor
          |
          +-- Existing target EC2 instances
               +-- Apache
               +-- Docker
               +-- Node Exporter
               +-- Apache Exporter
               +-- cAdvisor
```

Prometheus scrapes the target servers through their public IP addresses because the monitoring and target servers may be located in different VPCs.

Read the detailed design in [ARCHITECTURE.md](ARCHITECTURE.md).

## Quick start

1. Read [PREREQUISITES.md](PREREQUISITES.md).
2. Configure the AWS account, target EC2 tags, SSH key pairs, and GitLab runner.
3. Add all required GitLab CI/CD variables.
4. Review and secure `terraform/terraform.tfvars`.
5. Set `SKIP_JOB=false` in GitLab CI/CD variables.
6. Push to the `master` branch.
7. Follow the pipeline and verify the deployed services.

The full onboarding procedure is available in [STEPS.md](STEPS.md).

## Documentation

| Document | Purpose |
|---|---|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Infrastructure, networking, monitoring, and data-flow design |
| [PIPELINE.md](PIPELINE.md) | GitLab CI/CD stages, dependencies, variables, and execution flow |
| [PREREQUISITES.md](PREREQUISITES.md) | Accounts, tools, IAM, runner, EC2, tags, keys, and networking requirements |
| [STEPS.md](STEPS.md) | Complete setup guide for a new contributor or user |
| [SECURITY.md](SECURITY.md) | Secrets, ports, IAM, SSH, Grafana credentials, and production hardening |
| [TROUBLESHOOTING.md](TROUBLESHOOTING.md) | Common failures and diagnostic commands |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Contribution workflow and coding conventions |
| [ROADMAP.md](ROADMAP.md) | Optional future improvements |
| [CHANGELOG.md](CHANGELOG.md) | Project change history |
| [docs/IMAGES.md](docs/IMAGES.md) | Screenshot and diagram checklist |

## Repository layout

```text
.
├── .gitlab-ci.yml
├── terraform/
│   ├── provider.tf
│   ├── terraform.tf
│   ├── variables.tf
│   ├── terraform.tfvars
│   ├── vpc.tf
│   ├── subnets.tf
│   ├── route_tables.tf
│   ├── internet_gateway.tf
│   ├── security_group.tf
│   ├── key_pair.tf
│   ├── ami.tf
│   ├── ec2.tf
│   └── outputs.tf
├── ansible/
│   ├── ansible.cfg
│   ├── requirements.yml
│   ├── inventory/
│   │   ├── aws_ec2.yml
│   │   └── group_vars/
│   ├── playbooks/
│   └── roles/
├── docs/
│   └── images/
└── *.md
```

## Service URLs

After a successful deployment, use the monitoring server public IP from the Terraform output:

```text
Grafana:      http://MONITORING_PUBLIC_IP:3000
Prometheus:   http://MONITORING_PUBLIC_IP:9090
Alertmanager: http://MONITORING_PUBLIC_IP:9093
cAdvisor:     http://MONITORING_PUBLIC_IP:8080
```

Restrict public access before using this project beyond a temporary lab environment.

## Verification checklist

- GitLab pipeline finishes successfully
- Dynamic inventory shows one `role_monitoring` host and the expected `role_web` hosts
- Prometheus `/targets` shows all configured targets as `UP`
- Prometheus `/alerts` loads all rules
- Alertmanager receives a deliberately triggered test alert
- Grafana data source health reports successful Prometheus connectivity
- Grafana dashboards display host, Apache, Prometheus, and container data

## Important security notice

The example Terraform configuration currently permits broad public ingress for several service ports and can permit SSH from `0.0.0.0/0`. This is useful only for temporary lab testing. Read [SECURITY.md](SECURITY.md) and restrict every rule before production use.

## License

See [LICENSE](LICENSE).
