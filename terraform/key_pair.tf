resource "aws_key_pair" "name" {
  key_name   = var.key_name
  public_key = var.ssh_public_key_monitoringserver

  tags = {
    Name = var.key_name
  }
}