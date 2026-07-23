resource "aws_internet_gateway" "monitoring_vpc_gateway" {
  vpc_id = aws_vpc.monitoring_vpc.id

  tags = {
    Name = var.internet_gateway_name
  }
}