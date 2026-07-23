region                       = "ap-south-2"
key_name                     = "monitoring_key"
ami_image_owners             = ["099720109477"]
ami_image_name               = ["ubuntu/images/hvm-ssd-gp3/ubuntu-resolute-26.04-amd64-server-*"]
root_device_type             = ["ebs"]
virtualization_type          = ["hvm"]
instance_type                = "t3.micro"
monitoring_server_name       = "Prometheus-Grafana-Server"
monitoring_server_managed_by = "terraform"
monitoring_server_role       = "monitoring"
monitoring_server_env        = "production"
monitoring_server_type       = "Monitoring_Server"
security_group_name          = "monitoring_server_sg"
ingress_ports = {
  ssh   = 22
  http  = 80
  https = 443
}