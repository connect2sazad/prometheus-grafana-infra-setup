output "vpc_id" {
  value = aws_vpc.monitoring_vpc.id
}

output "internet_gateway_id" {
  value = aws_internet_gateway.monitoring_vpc_gateway.id
}

output "public_subnet_id" {
  value = aws_subnet.monitoring_public_subnet.id
}

output "private_subnet_id" {
  value = aws_subnet.monitoring_private_subnet.id
}

output "public_route_table_id" {
  value = aws_route_table.vpc_public_route_table.id
}

output "private_route_table_id" {
  value = aws_route_table.vpc_private_route_table.id
}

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