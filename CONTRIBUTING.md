# Contributing

## Workflow

1. Create a feature branch.
2. Make focused changes.
3. Run local validation where possible.
4. Open a merge request against `master`.
5. Include screenshots or logs for infrastructure behavior changes.

## Suggested branch names

```text
feature/add-blackbox-exporter
fix/grafana-dashboard-datasource
docs/update-pipeline-guide
```

## Commit messages

Use clear imperative messages:

```text
Add cAdvisor scrape configuration
Fix Grafana dashboard provisioning
Document GitLab variables
```

## Validation

```bash
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform init
terraform -chdir=terraform validate
ansible-playbook --syntax-check ansible/playbooks/configure_servers.yml
ansible-playbook --syntax-check ansible/playbooks/set_target_servers.yml
ansible-playbook --syntax-check ansible/playbooks/set_monitoring_server.yml
python3 -m json.tool ansible/roles/grafana/files/dashboards/node-exporter.json >/dev/null
```

## Role conventions

Every role should include:

- Defaults in `defaults/main.yml`
- Tasks in `tasks/main.yml`
- Jinja templates under `templates/`
- A complete `README.md`
- Health verification
- Idempotent tasks
- Explicit file ownership and permissions

## Secrets

Never include secrets in commits, examples, screenshots, logs, issues, or merge requests.
