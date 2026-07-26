# Security Policy and Deployment Hardening

## Supported use

This repository is suitable as a learning and portfolio project. The example networking is not production hardened by default.

## Secrets

Never commit:

- AWS access keys
- SSH private keys
- Grafana passwords
- Terraform state files
- `.env` files containing credentials
- Alertmanager notification credentials

Store secrets as protected GitLab CI/CD variables.

## GitLab variable handling

Recommended settings:

| Secret | Masked | Protected | File type |
|---|---:|---:|---:|
| AWS secret access key | Yes | Yes | No |
| Monitoring private key | Yes | Yes | Yes |
| Target private key | Yes | Yes | Yes |
| Grafana password | Yes | Yes | No |

Disable variable expansion for secrets containing characters that GitLab may interpret.

## Grafana credentials

Credentials are passed with Ansible extra variables and are not stored in role defaults. Grafana tasks that render credentials use `no_log` and restrictive file permissions.

Grafana initializes its administrator password on first database creation. Changing the environment variable later may not update an existing persistent database. Reset an existing password with:

```bash
docker exec grafana grafana cli admin reset-admin-password 'NEW_STRONG_PASSWORD'
```

Do not place the password directly in shell history on shared machines.

## SSH

The sample can allow SSH from `0.0.0.0/0`. Replace this with:

- The self-hosted runner's public IP `/32`
- A VPN CIDR
- A bastion host security group
- AWS Systems Manager Session Manager

Use separate deployment keys for monitoring and target servers. Rotate keys after exposure or personnel changes.

## Public service ports

The Terraform ingress loop currently allows configured service ports from `0.0.0.0/0`. Restrict access:

- Grafana: trusted users or reverse proxy only
- Prometheus: private/admin access only
- Alertmanager: private/admin access only
- cAdvisor: never public unless temporarily debugging

Prefer an HTTPS reverse proxy, VPN, private load balancer, or SSM port forwarding.

## Target exporter ports

Allow `9100`, `9117`, and `8080` only from the monitoring server public IP `/32` in the current cross-VPC design.

Node Exporter and cAdvisor reveal detailed host information. Treat them as sensitive endpoints.

## Apache server-status

The role configures:

```apache
Require local
```

This keeps `/server-status` local to the target host. Apache Exporter reaches it through host networking.

## AWS IAM

Use least privilege. Separate:

- Terraform infrastructure permissions
- Read-only inventory permissions

Consider temporary credentials through GitLab OpenID Connect instead of long-lived AWS access keys.

## Terraform state

Terraform state can contain sensitive infrastructure details. Do not commit state files. Use a secured remote backend with encryption, versioning, locking, and restricted IAM permissions.

## Container security

- Pin image versions instead of using `latest`
- Scan images for vulnerabilities
- Keep the host patched
- Limit privileged containers
- cAdvisor requires broad host access; deploy only on trusted hosts
- Do not expose the Docker socket through unauthenticated TCP

## Persistent data

Prometheus, Alertmanager, and Grafana store data on the EC2 root volume. Configure encrypted EBS volumes and backups if data retention matters.

## Secret detection

GitLab secret detection is enabled. Treat it as a safety net, not a substitute for review.

## Reporting a vulnerability

Do not open a public issue containing credentials or exploit details. Contact the repository owner privately and include:

- Affected component
- Reproduction steps
- Impact
- Suggested mitigation
