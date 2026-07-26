# Apache Exporter Role

Enables Apache `mod_status` locally and deploys Apache Exporter as a Docker container.

## Applied to

```text
role_web
```

## Port

```text
9117/tcp
```

Allow it only from the monitoring server.

## Variables

```yaml
apache_exporter_project_dir: /opt/apache-exporter
apache_exporter_image: quay.io/lusitaniae/apache-exporter:latest
apache_exporter_port: 9117
apache_status_config_path: /etc/apache2/conf-available/prometheus-status.conf
apache_status_url: http://127.0.0.1/server-status?auto
```

## Security

The Apache status location uses `Require local`. The exporter uses host networking to reach `127.0.0.1` on the EC2 host without exposing `/server-status` publicly.

## Tasks

- Enables Apache status module
- Templates the local status configuration
- Enables the Apache configuration
- Restarts Apache when required
- Verifies machine-readable status fields
- Starts Apache Exporter
- Verifies `/metrics`
- Confirms `apache_up 1`

## Verification

```bash
curl 'http://127.0.0.1/server-status?auto'
curl http://127.0.0.1:9117/metrics | grep '^apache_up'
docker logs apache-exporter --tail 100
```
