# GitLab CI/CD Pipeline

## Overview

The pipeline is defined in `.gitlab-ci.yml` and runs only for the `master` branch.

```text
secret-detection
      |
tf_init -> tf_fmt -> tf_validate -> tf_plan -> tf_apply
      |
test_inventory -> test_ansible_connection -> configure_servers
      |
set_target_servers -> set_monitoring_server
      |
manual tf_destroy
```

## Runner requirement

The repository currently assigns these tags to every job:

```yaml
default:
  tags:
    - aws-runner
    - docker
    - self-hosted
```

A GitLab runner must be online and registered with all three tags. The runner must support Docker-based jobs and must have outbound access to GitLab, AWS APIs, package repositories, and the EC2 public SSH endpoints.

## Pipeline control variable

The YAML contains a reusable `.skip_job` rule. The repository currently declares:

```yaml
SKIP_JOB: 'true'
```

To execute deployment jobs, create a GitLab CI/CD variable:

```text
SKIP_JOB=false
```

A project-level CI/CD variable overrides the YAML default.

## Stages

### `secret-detection`

Uses GitLab's `Security/Secret-Detection.gitlab-ci.yml` template to scan commits for accidentally committed secrets.

### `tf_init`

Initializes Terraform providers and modules in `terraform/`.

### `tf_fmt`

Runs:

```bash
terraform -chdir=terraform fmt -check -recursive
```

The stage fails when Terraform files are not formatted.

### `tf_validate`

Validates Terraform syntax and internal references.

### `tf_plan`

Creates a saved plan:

```text
terraform/tfplan
```

The plan is retained as a pipeline artifact for one hour.

### `tf_apply`

Applies the saved plan and creates or updates the monitoring infrastructure.

### `test_inventory`

- Verifies AWS credentials with `aws sts get-caller-identity`
- Installs Ansible and AWS Python libraries
- Installs Ansible collections
- Prints the dynamic inventory graph and full inventory

Expected groups include:

```text
role_monitoring
role_web
```

### `test_ansible_connection`

Copies the two GitLab file variables into `/root/.ssh/` and runs Ansible ping tests against monitoring and target groups.

### `configure_servers`

Runs `playbooks/configure_servers.yml` against monitoring and target servers. It applies:

- `common`
- `docker`
- `cadvisor`

### `set_target_servers`

Runs `playbooks/set_target_servers.yml` against `role_web` and applies:

- `node_exporter`
- `apache_exporter`

### `set_monitoring_server`

Runs `playbooks/set_monitoring_server.yml` against `role_monitoring` and passes Grafana credentials from GitLab variables. It applies:

- `alertmanager`
- `prometheus`
- `grafana`

### `tf_destroy`

A manual job that checks the Terraform state and destroys managed infrastructure when requested.

### `tf_auto_destroy`

The current job definition contains failure rules but no destruction script. Treat it as incomplete. Do not rely on it for cleanup unless a tested destroy script is added.

## Required CI/CD variables

| Variable | Type | Masked | Protected | Purpose |
|---|---|---:|---:|---|
| `AWS_ACCESS_KEY_ID` | Variable | Yes | Yes | AWS API authentication |
| `AWS_SECRET_ACCESS_KEY` | Variable | Yes | Yes | AWS API authentication |
| `AWS_DEFAULT_REGION` | Variable | No | Optional | Use `ap-south-2` unless configuration changes |
| `TF_VAR_ssh_public_key_monitoringserver` | Variable | No | Yes | Public key registered by Terraform |
| `SSH_PRIVATE_KEY_MONITORINGSERVER` | **File** | Yes | Yes | Private key matching the monitoring public key |
| `SSH_PRIVATE_KEY_WEBSERVERS` | **File** | Yes | Yes | Private key for existing target servers |
| `GRAFANA_ADMIN_USER` | Variable | No | Yes | Grafana administrator username |
| `GRAFANA_ADMIN_PASSWORD` | Variable | Yes | Yes | Grafana administrator password, minimum 12 characters |
| `SKIP_JOB` | Variable | No | Optional | Set to `false` to execute deployment stages |

## Job dependency behavior

Jobs use `needs` to start as soon as their dependencies finish. Do not remove connectivity and inventory tests; they provide clear failures before configuration changes begin.

## Cache and artifacts

Terraform provider data is cached:

```text
terraform/.terraform/
terraform/.terraform.lock.hcl
```

The saved Terraform plan is passed as an artifact from `tf_plan` to `tf_apply`.

## Recommended improvements

- Pin Terraform provider and container image versions
- Use an S3 backend with DynamoDB locking or another remote backend
- Add `ansible-lint`, `yamllint`, and JSON validation stages
- Generate and publish Terraform plan summaries
- Add post-deployment API tests
- Add a tested failure-cleanup strategy instead of automatic destructive behavior
