variable "region" {
  type = string
}

variable "monitoring_server_vpc_name" {
  type = string
}

variable "vpc_cidr_block" {
  type = string
}

variable "internet_gateway_name" {
  type = string
}

variable "public_subnet_name" {
  type = string
}

variable "private_subnet_name" {
  type = string
}

variable "public_subnet_cidr_block" {
  type = string
}

variable "private_subnet_cidr_block" {
  type = string
}

variable "public_route_table_cidr_block" {
  type = string
}

variable "public_route_table_name" {
  type = string
}

variable "private_route_table_cidr_block" {
  type = string
}

variable "private_route_table_name" {
  type = string
}

variable "ssh_public_key_monitoringserver" {
  description = "Public key used for EC2 SSH access"
  type        = string
}

variable "key_name" {
  type = string
}

variable "ami_image_owners" {
  type = list(string)
}

variable "ami_image_name" {
  type = list(string)
}

variable "root_device_type" {
  type = list(string)
}

variable "virtualization_type" {
  type = list(string)
}

variable "instance_type" {
  type = string
}

variable "monitoring_server_name" {
  type = string
}

variable "monitoring_server_managed_by" {
  type = string
}

variable "monitoring_server_role" {
  type = string
}

variable "monitoring_server_env" {
  type = string
}

variable "monitoring_server_type" {
  type = string
}

variable "security_group_name" {
  type = string
}

variable "ingress_ports" {
  type = map(number)
}

variable "allowed_ssh_cidr_block_sg" {
  type = string
}

variable "monitoring_enabled" {
  type = string
}