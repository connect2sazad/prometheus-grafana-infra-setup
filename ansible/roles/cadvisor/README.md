# cAdvisor Role

Deploys cAdvisor to collect Docker-container CPU, memory, filesystem, and network metrics.

## Applied to

The `configure_servers.yml` playbook applies the role to monitoring and target servers.

## Port

```text
8080/tcp
```

Target-server port 8080 must be reachable only from the monitoring server. Monitoring-host cAdvisor can be scraped through the shared Docker network.

## Variables

```yaml
cadvisor_project_dir: /opt/cadvisor
cadvisor_image: gcr.io/cadvisor/cadvisor:latest
cadvisor_container_name: cadvisor
cadvisor_port: 8080
cadvisor_join_monitoring_network: false
```

`role_monitoring.yml` sets:

```yaml
cadvisor_join_monitoring_network: true
```

## Host access

cAdvisor runs privileged and mounts host paths including `/`, `/var/run`, `/sys`, `/var/lib/docker`, and `/dev/disk` read-only. Deploy it only on trusted hosts.

## Tasks

- Conditionally creates the external `monitoring` network
- Creates `/opt/cadvisor`
- Generates Docker Compose configuration
- Starts cAdvisor
- Verifies port 8080 and `/metrics`

## Verification

```bash
curl http://127.0.0.1:8080/metrics | head
docker logs cadvisor --tail 100
```

Prometheus query:

```promql
container_cpu_usage_seconds_total
```
