terraform {
  required_version = "~> 1.15.8"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  cloud {
    organization = "prometheus_grafana_monitoring_server"

    workspaces {
      name = "dev"
    }
  }
}