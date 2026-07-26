# Prometheus Role

Deploys Prometheus on the monitoring server, generates target configuration from AWS dynamic inventory, installs alert rules, validates configuration, and verifies readiness.

## Applied to

```text
role_monitoring
```

## Port

```text
9090/tcp
```

## Directories

```text
/opt/prometheus/
├── config/prometheus.yml
├── rules/alerts.yml
├── data/
└── docker-compose.yml
```

## Dynamic targets

The Jinja template loops through `groups['role_web']` and uses each host's `ansible_host` public IP. This supports monitoring targets located in separate VPCs.

## Scrape jobs

- Prometheus self-monitoring
- Node Exporter targets
- Apache Exporter targets
- Target-server cAdvisor
- Monitoring-server cAdvisor

## Alert rules

Rules include availability and resource conditions such as:

- Target down
- Node Exporter down
- Apache Exporter down
- Apache service down
- High CPU
- High memory
- Low disk space
- High system load

## Validation

The role runs `promtool check config` before starting or recreating the container.

## Docker network

Prometheus joins the external `monitoring` network and reaches:

```text
alertmanager:9093
cadvisor:8080
```

## Verification

```bash
curl http://127.0.0.1:9090/-/ready
curl http://127.0.0.1:9090/api/v1/targets
docker logs prometheus --tail 100
```

Useful URLs:

```text
/targets
/alerts
/rules
```
