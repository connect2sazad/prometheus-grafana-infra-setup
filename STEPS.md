# Complete Setup Guide

This guide explains how a new user can deploy the monitoring server and connect it to existing Apache target servers using the GitLab pipeline.

## 1. Fork or clone the repository

Primary GitLab project:

```text
https://gitlab.com/connect2sazad/prometheus-grafana-infra-setup
```

Clone:

```bash
git clone https://gitlab.com/connect2sazad/prometheus-grafana-infra-setup.git
cd prometheus-grafana-infra-setup
```

When using a GitHub mirror, create or import the project into GitLab because the deployment workflow is GitLab CI/CD based.

## 2. Prepare the existing target servers

Confirm Apache is running:

```bash
sudo systemctl status apache2
```

Add the following AWS tags to every target instance:

```text
Monitoring=enabled
Environment=production
Role=web
ServerType=Web_Server
```

The inventory discovers only running instances that match the first two tags.

## 3. Prepare SSH keys

### Monitoring key

```bash
ssh-keygen -t ed25519 -C "monitoring-server" -f monitoring_key
```

Copy the content of `monitoring_key.pub`; it will become `TF_VAR_ssh_public_key_monitoringserver`.

### Target key

Use the private key that already matches the target EC2 instances. If creating new targets, create and register a dedicated key pair before launching them.

## 4. Configure security groups

### Temporary bootstrap

The GitLab runner must reach port `22` on all instances.

### Exporter access

After Terraform creates the monitoring instance, allow its public IP `/32` on each target security group:

```text
TCP 9100 from MONITORING_PUBLIC_IP/32
TCP 9117 from MONITORING_PUBLIC_IP/32
TCP 8080 from MONITORING_PUBLIC_IP/32
```

Because target and monitoring servers may be in separate VPCs, the current design uses public IPs.

## 5. Configure a GitLab runner

Register a self-hosted runner with tags:

```text
aws-runner,docker,self-hosted
```

Confirm the runner is online under:

```text
GitLab project -> Settings -> CI/CD -> Runners
```

## 6. Create GitLab CI/CD variables

Open:

```text
GitLab project -> Settings -> CI/CD -> Variables
```

Create:

```text
AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY
AWS_DEFAULT_REGION=ap-south-2
TF_VAR_ssh_public_key_monitoringserver
SSH_PRIVATE_KEY_MONITORINGSERVER   (File type)
SSH_PRIVATE_KEY_WEBSERVERS         (File type)
GRAFANA_ADMIN_USER
GRAFANA_ADMIN_PASSWORD
SKIP_JOB=false
```

Use masked and protected settings for credentials. The Grafana password must have at least 12 characters and must not be `admin`.

## 7. Review Terraform configuration

Open:

```text
terraform/terraform.tfvars
```

Review the region, CIDRs, AMI filter, instance type, names, tags, and ingress rules.

For safer access, replace:

```hcl
allowed_ssh_cidr_block_sg = "0.0.0.0/0"
```

with a trusted runner or administrator CIDR.

The service ingress rules are currently generated with `0.0.0.0/0` in `security_group.tf`. Restrict them before production use.

## 8. Push to the master branch

```bash
git add .
git commit -m "Configure monitoring deployment"
git push origin master
```

The workflow runs only for `master`.

## 9. Follow the pipeline

Expected sequence:

```text
secret-detection
terraform validation and apply
dynamic inventory validation
Ansible ping
common packages and Docker
cAdvisor on all Docker hosts
Node Exporter and Apache Exporter on targets
Alertmanager, Prometheus and Grafana on monitoring server
```

## 10. Capture the monitoring server IP

From the `tf_apply` job or locally:

```bash
terraform -chdir=terraform output monitoring_server_public_ip
```

## 11. Verify dynamic inventory

Expected graph:

```text
@role_monitoring:
  |--MONITORING_PUBLIC_IP
@role_web:
  |--TARGET_1_PUBLIC_IP
  |--TARGET_2_PUBLIC_IP
```

If more than one monitoring host appears, stop or retag old monitoring instances.

## 12. Verify services

Open:

```text
Prometheus:   http://MONITORING_PUBLIC_IP:9090
Alertmanager: http://MONITORING_PUBLIC_IP:9093
Grafana:      http://MONITORING_PUBLIC_IP:3000
cAdvisor:     http://MONITORING_PUBLIC_IP:8080
```

## 13. Verify Prometheus targets

Open:

```text
http://MONITORING_PUBLIC_IP:9090/targets
```

Expected jobs:

- `prometheus`
- `node_exporter`
- `apache_exporter`
- `cadvisor_web`
- `cadvisor_monitoring`

All endpoints should be `UP`.

## 14. Verify Grafana

Log in using `GRAFANA_ADMIN_USER` and `GRAFANA_ADMIN_PASSWORD`.

Confirm:

```text
Connections -> Data sources -> Prometheus
```

Then open Explore and run:

```promql
up
```

Open the provisioned `Infrastructure` folder and verify dashboards.

## 15. Test alerting

Stop Apache on one target:

```bash
sudo systemctl stop apache2
```

After the rule's `for` duration, verify:

```text
Prometheus /alerts -> ApacheServiceDown FIRING
Alertmanager -> active alert group
```

Restore Apache:

```bash
sudo systemctl start apache2
```

Confirm the alert resolves.

## 16. Destroy the monitoring infrastructure

Use the manual `tf_destroy` GitLab job. This destroys Terraform-managed resources only. It does not destroy the existing target servers.

## 17. Post-deployment hardening

Before keeping the stack online:

- Restrict SSH
- Restrict ports 3000, 9090, 9093, and 8080
- Put Grafana behind HTTPS
- Disable direct public Prometheus and Alertmanager access
- Pin Docker image versions
- Move Terraform state to a protected remote backend
- Configure backups
