# Grafana Role

Deploys Grafana, provisions Prometheus as the default data source, provisions dashboard files, uses persistent storage, and verifies both Grafana health and Prometheus connectivity.

## Applied to

```text
role_monitoring
```

## Port

```text
3000/tcp
```

## Credentials

The role defaults intentionally contain empty credentials. Supply:

```text
GRAFANA_ADMIN_USER
GRAFANA_ADMIN_PASSWORD
```

through GitLab CI/CD. The password must have at least 12 characters and must not be `admin`.

## Directories

```text
/opt/grafana/
├── config/grafana.ini
├── provisioning/
│   ├── datasources/prometheus.yml
│   └── dashboards/dashboards.yml
├── dashboards/
├── data/
└── docker-compose.yml
```

## Provisioned data source

```text
Name: Prometheus
UID: prometheus
URL: http://prometheus:9090
```

## Provisioned dashboards

Dashboard JSON files under `files/dashboards/` are copied automatically. Current dashboard categories include:

- Node Exporter
- Apache
- Prometheus
- cAdvisor / Docker containers

## Docker network

Grafana joins the external `monitoring` network and accesses Prometheus by container DNS.

## Tasks

- Validates credentials
- Creates network and directories
- Renders secure Grafana configuration
- Provisions data source and dashboard provider
- Copies JSON dashboards
- Starts/recreates Grafana
- Verifies `/api/health`
- Verifies Prometheus data-source health through Grafana API

## Verification

```bash
curl http://127.0.0.1:3000/api/health
docker logs grafana --tail 200
docker exec grafana ls -lh /var/lib/grafana/dashboards
```

In Grafana Explore, run:

```promql
up
```
