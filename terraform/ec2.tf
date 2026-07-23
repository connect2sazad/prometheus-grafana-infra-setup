resource "aws_instance" "monitoring_server" {
  ami           = data.aws_ami.monitoring_server_ami.id
  instance_type = var.instance_type
  key_name      = aws_key_pair.monitoring_key.key_name

  subnet_id = aws_subnet.monitoring_public_subnet.id

  vpc_security_group_ids = [aws_security_group.monitoring_server_security_group.id]

  associate_public_ip_address = true

  tags = {
    Name        = var.monitoring_server_name
    ManagedBy   = var.monitoring_server_managed_by
    Role        = var.monitoring_server_role
    Environment = var.monitoring_server_env
    ServerType  = var.monitoring_server_type
    Monitoring  = var.monitoring_enabled
  }

}