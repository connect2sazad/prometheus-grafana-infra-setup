resource "aws_security_group" "monitoring_server_security_group" {
  name = var.security_group_name

  vpc_id = aws_vpc.monitoring_vpc.id

  tags = {
    Name = var.security_group_name
  }
}

resource "aws_vpc_security_group_ingress_rule" "monitoring_server_security_group_ingress" {
  security_group_id = aws_security_group.monitoring_server_security_group.id

  for_each    = var.ingress_ports
  cidr_ipv4   = "0.0.0.0/0"
  from_port   = each.value
  to_port     = each.value
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "monitoring_server_security_group_ingress_ssh" {
  security_group_id = aws_security_group.monitoring_server_security_group.id

  cidr_ipv4   = var.allowed_ssh_cidr_block_sg
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
  description = "SSH access from administrator IP"
}

resource "aws_vpc_security_group_egress_rule" "monitoring_server_security_group_egress" {
  security_group_id = aws_security_group.monitoring_server_security_group.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}