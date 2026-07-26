# Architecture

## Purpose

This project automates a monitoring platform for existing Apache web servers. Terraform creates the dedicated AWS monitoring server. Ansible discovers both the monitoring server and pre-existing target servers through AWS tags and configures the complete stack with Docker.

## Logical architecture

```text
                                      +------------------------+
                                      |       GitLab CI/CD      |
                                      | Terraform + Ansible     |
                                      +-----------+------------+
                                                  |
                             AWS API / SSH        |
                                                  v
+----------------------------------+     +----------------------------------+
| Monitoring VPC                   |     | Existing target VPC(s)           |
|                                  |     |                                  |
| Monitoring EC2                   |     | Target EC2 1 / Target EC2 2      |
| +------------------------------+ |     | +------------------------------+ |
| | Docker                       | |     | | Apache HTTP Server           | |
| | - Prometheus :9090           | |     | | Docker                       | |
| | - Alertmanager :9093         | |     | | - Node Exporter :9100       | |
| | - Grafana :3000              | |     | | - Apache Exporter :9117     | |
| | - cAdvisor :8080             | |     | | - cAdvisor :8080            | |
| +------------------------------+ |     | +------------------------------+ |
+------------------+---------------+     +------------------+---------------+
                   |                                          ^
                   +----- Public-IP metric scraping -----------+
```

## Infrastructure boundary

Terraform in this repository creates:

- Monitoring VPC
- Public and private subnets
- Internet gateway
- Route tables and associations
- Monitoring security group
- AWS key pair from a supplied public key
- One monitoring EC2 instance

Terraform does **not** create the target web servers. They must already exist and be reachable from the CI runner and monitoring server.

## AWS tags and dynamic inventory

The inventory filters running instances with:

```text
Monitoring = enabled
Environment = production
```

It creates groups from tags:

```text
Role=monitoring  -> role_monitoring
Role=web         -> role_web
```

Recommended target tags:

| Tag | Monitoring server | Target server |
|---|---|---|
| `Monitoring` | `enabled` | `enabled` |
| `Environment` | `production` | `production` |
| `Role` | `monitoring` | `web` |
| `ServerType` | `Monitoring_Server` | `Web_Server` |
| `Name` | descriptive name | descriptive name |

## Network design

The monitoring and target instances may be in different VPCs. Therefore:

- Ansible connects through public IPs.
- Prometheus uses target public IPs generated from inventory.
- Target security groups must allow exporter ports from the monitoring server public IP.
- Exporter ports must not remain open to the entire internet.

A production alternative is VPC peering, Transit Gateway, VPN, or a shared VPC, allowing private-IP scraping.

## Docker networking on the monitoring host

Prometheus, Alertmanager, Grafana, and monitoring-host cAdvisor share an external Docker network named `monitoring`.

```text
Grafana      -> http://prometheus:9090
Prometheus   -> http://alertmanager:9093
Prometheus   -> http://cadvisor:8080
```

This avoids using public ports for communication between containers on the same host.

## Metrics flow

```text
Node Exporter ------+
Apache Exporter ----+--> Prometheus --> Grafana dashboards
cAdvisor -----------+         |
                              +--> alert rules --> Alertmanager
```

### Node Exporter

Provides host CPU, memory, filesystem, disk, load, operating-system, and network metrics.

### Apache Exporter

Reads Apache's local `/server-status?auto` endpoint and exposes Apache-specific Prometheus metrics.

### cAdvisor

Provides Docker-container CPU, memory, filesystem, and network metrics.

### Prometheus

- Scrapes exporters
- Stores time-series data
- Evaluates alert rules
- Sends firing alerts to Alertmanager

### Alertmanager

- Groups alerts
- Routes notifications
- Supports silencing and inhibition
- Currently uses a default receiver unless notification integrations are added

### Grafana

- Uses Prometheus as its provisioned data source
- Loads dashboard JSON files through file provisioning
- Persists its database under `/opt/grafana/data`

## Configuration flow

```text
Git repository
   |
   +-- Terraform templates and variables
   +-- Ansible roles and Jinja templates
   +-- Prometheus alert rules
   +-- Grafana dashboard JSON files
   |
GitLab pipeline
   |
   +-- validates
   +-- provisions
   +-- configures
   +-- verifies
```

## Persistence

| Service | Host path | Container path |
|---|---|---|
| Prometheus | `/opt/prometheus/data` | `/prometheus` |
| Alertmanager | `/opt/alertmanager/data` | `/alertmanager` |
| Grafana | `/opt/grafana/data` | `/var/lib/grafana` |

Destroying the EC2 instance destroys local monitoring data unless backups or external storage are configured.

## Design decisions

### Why Terraform and Ansible?

Terraform manages infrastructure lifecycle. Ansible manages operating-system and application configuration. Keeping these concerns separate improves repeatability and maintainability.

### Why Docker Compose?

Docker Compose provides consistent deployment, straightforward volume mapping, predictable service restart behavior, and simple rollback or inspection commands.

### Why generated Prometheus targets?

The Ansible template uses dynamic inventory, avoiding hard-coded target IP addresses in the repository.

### Why provision Grafana dashboards?

Provisioning keeps dashboards version-controlled and makes a new deployment usable without manual UI imports.
