# Alertmanager Role

Deploys Alertmanager, validates its configuration, attaches it to the shared monitoring Docker network, and verifies readiness.

## Applied to

```text
role_monitoring
```

## Port

```text
9093/tcp
```

## Directories

```text
/opt/alertmanager/
├── config/alertmanager.yml
├── data/
└── docker-compose.yml
```

## Configuration

The default route groups alerts by alert name, job, and instance. The current receiver is a placeholder and does not send external notifications.

## Validation

The role runs:

```text
amtool check-config
```

before starting the service.

## Docker network

Alertmanager joins `monitoring`, allowing Prometheus to send alerts to:

```text
alertmanager:9093
```

## Verification

```bash
curl http://127.0.0.1:9093/-/ready
docker logs alertmanager --tail 100
docker network inspect monitoring
```

## Extending receivers

Store email, Slack, Teams, or webhook credentials in protected CI/CD variables. Do not commit them in `alertmanager.yml.j2`.
