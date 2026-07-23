resource "aws_vpc" "monitoring_vpc" {
  cidr_block = var.vpc_cidr_block

  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = var.monitoring_server_vpc_name
  }
}