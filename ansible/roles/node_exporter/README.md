# Node Exporter Role

Deploys Prometheus Node Exporter as a Docker Compose service on target web servers.

## Purpose

Exposes host-level CPU, memory, filesystem, disk, load, network, and operating-system metrics.

## Applied to

```text
role_web
```

## Port

```text
9100/tcp
```

Allow this port only from the monitoring server.

## Variables

```yaml
node_exporter_project_dir: /opt/node-exporter
node_exporter_image: prom/node-exporter:latest
node_exporter_container_name: node-exporter
node_exporter_port: 9100
```

## Host access

The Compose service mounts the host root filesystem read-only and uses `--path.rootfs=/host` so metrics represent the EC2 host rather than the container filesystem.

## Tasks

- Creates the project directory
- Generates `docker-compose.yml`
- Starts the service
- Waits for port 9100
- Verifies `/metrics` returns HTTP 200

## Verification

```bash
curl http://127.0.0.1:9100/metrics | head
docker logs node-exporter --tail 100
```

Prometheus query:

```promql
node_uname_info
```
