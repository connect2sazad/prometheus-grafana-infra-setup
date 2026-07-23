region                       = "ap-south-2"
key_name                     = "monitoring_key"
ami_image_name               = "ubuntu"
root_device_type             = "ebs"
virtualization_type          = "hvm"
instance_type                = "t3.micro"
monitoring_server_name       = "Prometheus-Grafana-Server"
monitoring_server_managed_by = "terraform"
monitoring_server_role       = "monitoring"
monitoring_server_env        = "production"
monitoring_server_type       = "Monitoring-Server"
security_group_name          = "monitoring_server_sg"
ingress_ports = {
  ssh   = 22
  http  = 80
  https = 443
}