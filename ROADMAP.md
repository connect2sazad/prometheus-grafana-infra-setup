# Roadmap

The current stack is sufficient for a strong DevOps portfolio project. The items below are optional operational improvements.

## High priority hardening

- Restrict all public ingress
- Add HTTPS reverse proxy for Grafana
- Move Terraform state to a remote encrypted backend
- Pin all Docker images and provider versions
- Add backup and restore procedures
- Use AWS OIDC instead of long-lived access keys

## Observability improvements

- Blackbox Exporter for HTTP, TCP, DNS, and TLS checks
- Loki and Promtail for logs
- Alert notification receivers for email, Slack, or Microsoft Teams
- Recording rules
- Retention and storage sizing

## Automation improvements

- `ansible-lint` and `yamllint`
- Dashboard JSON validation
- Molecule role tests
- Terraform plan report in merge requests
- Automated post-deployment smoke tests

## Architecture improvements

- Private networking between VPCs
- SSM instead of public SSH
- High-availability Prometheus and Alertmanager
- Managed Grafana or long-term metrics storage
- Multi-environment support
