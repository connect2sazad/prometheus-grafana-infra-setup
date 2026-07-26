# Troubleshooting

## Fast diagnostic checklist

1. Confirm the GitLab runner is online.
2. Confirm `SKIP_JOB=false`.
3. Confirm AWS credentials with `aws sts get-caller-identity`.
4. Inspect dynamic inventory.
5. Run Ansible ping by group.
6. Check security groups and public IP changes.
7. Check Docker containers and logs.
8. Check Prometheus targets.
9. Check Grafana provisioning logs.

## Pipeline jobs remain pending

Cause: no runner matches all default tags.

Required tags:

```text
aws-runner
docker
self-hosted
```

Check GitLab runner status and tag spelling.

## Jobs are skipped

The pipeline uses `.skip_job` and defaults `SKIP_JOB` to `true`.

Create or update:

```text
SKIP_JOB=false
```

## Terraform cannot find an Ubuntu AMI

The configured AMI filter may not exist in the selected region. Verify:

```bash
aws ec2 describe-images \
  --region ap-south-2 \
  --owners 099720109477 \
  --filters 'Name=name,Values=ubuntu/images/hvm-ssd-gp3/ubuntu-resolute-26.04-amd64-server-*'
```

Update `ami_image_name` when necessary.

## Terraform format job fails

Run:

```bash
terraform -chdir=terraform fmt -recursive
```

Commit the formatted files.

## Dynamic inventory is empty

Verify:

```bash
cd ansible
ansible-inventory -i inventory/aws_ec2.yml --graph
```

Check:

- AWS region
- Instance state is `running`
- `Monitoring=enabled`
- `Environment=production`
- AWS describe permissions

## Reserved `tags` warning

The AWS inventory collection may expose a deprecated `tags` host variable. The project uses `ec2_tags` in keyed groups. This warning does not normally cause SSH or deployment failure.

## SSH timeout

Example:

```text
ssh: connect to host ... port 22: Connection timed out
```

Check:

- Port 22 security-group source
- Network ACLs
- Public IP association
- Route table and internet gateway
- Runner public IP

## SSH permission denied

Example:

```text
Permission denied (publickey)
```

Check:

- GitLab variable type is **File**
- Monitoring and target keys are not reversed
- Public key attached to the instance matches the private key
- Group vars point to the correct path

Inspect selected key variable:

```bash
cd ansible
ansible role_monitoring -m debug -a 'var=ansible_ssh_private_key_file'
ansible role_web -m debug -a 'var=ansible_ssh_private_key_file'
```

## Docker package installation fails

Check Ubuntu package availability:

```bash
apt-cache policy docker.io docker-compose-v2
```

Check apt locks and retry after cloud-init finishes.

## Container does not start

```bash
docker ps -a
docker logs CONTAINER_NAME --tail 200
docker compose -f /opt/SERVICE/docker-compose.yml config
```

## Prometheus configuration validation fails

Run on the monitoring server:

```bash
docker run --rm \
  --entrypoint promtool \
  -v /opt/prometheus/config/prometheus.yml:/etc/prometheus/prometheus.yml:ro \
  -v /opt/prometheus/rules:/etc/prometheus/rules:ro \
  prom/prometheus:latest \
  check config /etc/prometheus/prometheus.yml
```

Do not mount `/etc/prometheus` read-only and then attempt a nested mount under `/etc/prometheus/rules`; Docker cannot create the nested mount point.

## Prometheus UI works but targets are DOWN

Open:

```text
http://MONITORING_IP:9090/targets
```

A timeout usually indicates security-group or routing failure. A connection refusal usually indicates the exporter is not listening.

From the monitoring server:

```bash
curl --connect-timeout 5 http://TARGET_PUBLIC_IP:9100/metrics
curl --connect-timeout 5 http://TARGET_PUBLIC_IP:9117/metrics
curl --connect-timeout 5 http://TARGET_PUBLIC_IP:8080/metrics
```

## Private-IP targets time out

Monitoring and target servers are in different VPCs. Private addresses are not routable without peering, Transit Gateway, VPN, or shared networking. The current template should use `ansible_host`, which is the public IP.

## Apache Exporter returns `apache_up 0`

Check Apache:

```bash
sudo systemctl status apache2
curl 'http://127.0.0.1/server-status?auto'
docker logs apache-exporter --tail 100
curl http://127.0.0.1:9117/metrics | grep '^apache_up'
```

Verify `mod_status` and the `prometheus-status` configuration are enabled.

## Alert remains pending

A rule with:

```yaml
for: 2m
```

must remain true for two minutes before it becomes firing. Alertmanager receives firing alerts, not inactive rules.

## Alertmanager shows no alerts

Confirm a rule is `FIRING` in Prometheus. Then test container connectivity:

```bash
docker exec prometheus wget -qO- http://alertmanager:9093/-/ready
docker network inspect monitoring
```

Both `prometheus` and `alertmanager` must be attached to the `monitoring` network.

## Grafana works but data source fails

```bash
docker exec grafana getent hosts prometheus
docker exec grafana wget -qO- http://prometheus:9090/-/ready
docker logs grafana --tail 200
```

The data-source URL must be:

```text
http://prometheus:9090
```

not `127.0.0.1`.

## Grafana dashboard provisioning reports `EOF`

The JSON file is empty or truncated.

```bash
docker exec grafana ls -lh /var/lib/grafana/dashboards
docker exec grafana head -n 3 /var/lib/grafana/dashboards/node-exporter.json
python3 -m json.tool dashboard.json >/dev/null
```

## Dashboard loads but shows no data

Check:

- Dashboard data-source UID matches `prometheus`
- PromQL uses current metric names
- Dashboard variables resolve to actual job and instance labels
- Time range includes collected data

Test metrics in Grafana Explore:

```promql
up
apache_up
container_cpu_usage_seconds_total
prometheus_build_info
```

## cAdvisor monitoring host target is DOWN

Prometheus should scrape:

```text
cadvisor:8080
```

The monitoring cAdvisor container must join the external `monitoring` network. Inspect:

```bash
docker network inspect monitoring
docker logs cadvisor --tail 100
```

## Grafana password variable changed but login did not

The persistent Grafana database retains the original password. Reset it:

```bash
docker exec grafana grafana cli admin reset-admin-password 'NEW_PASSWORD'
```

## More than one monitoring host is configured

Inspect inventory:

```bash
ansible-inventory -i ansible/inventory/aws_ec2.yml --graph
```

Stop or retag stale EC2 instances with `Role=monitoring`.
