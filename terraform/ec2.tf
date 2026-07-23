resource "aws_instance" "monitoring_server" {
  ami           = data.aws_ami.monitoring_server_ami.id
  instance_type = var.instance_type
  key_name      = aws_key_pair.name.key_name

  tags = {
    Name        = var.monitoring_server_name
    ManagedBy   = var.monitoring_server_managed_by
    Role        = var.monitoring_server_role
    Environment = var.monitoring_server_env
    ServerType  = var.monitoring_server_type
  }

  associate_public_ip_address = true
}