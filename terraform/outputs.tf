output "monitoring_ami_id" {
  value = data.aws_ami.monitoring_server_ami.id
}

output "monitoring_server_public_ip" {
  value = aws_instance.monitoring_server.public_ip
}

output "monitoring_server_private_ip" {
  value = aws_instance.monitoring_server.private_ip
}

output "monitoring_server_instance_id" {
  value = aws_instance.monitoring_server.id
}

output "monitoring_server_name_tag" {
  value = aws_instance.monitoring_server.tags["Name"]
}

output "monitoring_server_role_tag" {
  value = aws_instance.monitoring_server.tags["Role"]
}

output "monitoring_server_environment_tag" {
  value = aws_instance.monitoring_server.tags["Environment"]
}

output "monitoring_server_server_type_tag" {
  value = aws_instance.monitoring_server.tags["ServerType"]
}

output "security_group_id" {
  value = aws_security_group.monitoring_server_security_group.id
}