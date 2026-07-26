# Image and Screenshot Guide

Add images under:

```text
docs/images/
```

Use PNG for screenshots and SVG or PNG for diagrams. Blur account IDs, credentials, private keys, tokens, and unnecessary public IP addresses.

## Required images

### `architecture-overview.png`

Create an architecture diagram showing:

- GitLab CI/CD
- Terraform
- AWS monitoring VPC
- Monitoring EC2
- Existing target EC2 instances
- Prometheus, Alertmanager, Grafana, cAdvisor
- Node Exporter and Apache Exporter
- Public-IP metric flow between VPCs

You can create it with:

- diagrams.net / draw.io
- Excalidraw
- Lucidchart
- Mermaid exported to PNG

### `pipeline-success.png`

Source:

```text
GitLab -> Build -> Pipelines -> latest successful pipeline
```

Capture all stages showing green status.

### `prometheus-targets.png`

Source:

```text
http://MONITORING_IP:9090/targets
```

Capture all jobs as `UP`, including Node Exporter, Apache Exporter, and cAdvisor.

### `prometheus-alerts.png`

Source:

```text
http://MONITORING_IP:9090/alerts
```

Capture loaded availability and resource alert rules.

### `alertmanager-firing.png`

Temporarily stop Apache on one target, wait for the alert to fire, and capture:

```text
http://MONITORING_IP:9093
```

Restart Apache immediately afterward.

### `grafana-node-exporter.png`

Source:

```text
Grafana -> Dashboards -> Infrastructure -> Node Exporter
```

Choose a view showing CPU, RAM, disk, and network data.

### `grafana-apache.png`

Capture the Apache dashboard with worker, uptime, and request metrics.

### `grafana-cadvisor.png`

Capture the Docker/cAdvisor dashboard with container CPU and memory metrics.

### `grafana-prometheus.png`

Capture the Prometheus self-monitoring dashboard.

## Optional images

- Terraform apply output with sensitive values hidden
- AWS EC2 console showing monitoring and target tags
- Ansible inventory graph
- GitLab CI/CD variable names with values hidden
- Grafana provisioned Prometheus data source health

## Recommended README placement

Use only the architecture image near the top of the root README. Add a screenshot gallery below the feature overview once the images exist:

```markdown
## Screenshots

| Pipeline | Prometheus targets |
|---|---|
| ![Pipeline](docs/images/pipeline-success.png) | ![Targets](docs/images/prometheus-targets.png) |

| Grafana host metrics | Alertmanager |
|---|---|
| ![Grafana](docs/images/grafana-node-exporter.png) | ![Alertmanager](docs/images/alertmanager-firing.png) |
```
