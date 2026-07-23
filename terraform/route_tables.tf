resource "aws_route_table" "vpc_public_route_table" {
  vpc_id = aws_vpc.monitoring_vpc.id

  route {
    cidr_block = var.public_route_table_cidr_block
    gateway_id = aws_internet_gateway.monitoring_vpc_gateway.id
  }

  tags = {
    Name = var.public_route_table_name
  }
}


resource "aws_route_table" "vpc_private_route_table" {
  vpc_id = aws_vpc.monitoring_vpc.id

  route {
    cidr_block = var.private_route_table_cidr_block
  }

  tags = {
    Name = var.private_route_table_name
  }
}

resource "aws_route_table_association" "vpc_public_route_table_association" {
  route_table_id = aws_route_table.vpc_public_route_table.id
  subnet_id      = aws_subnet.monitoring_public_subnet.id
}

resource "aws_route_table_association" "vpc_private_route_table_association" {
  route_table_id = aws_route_table.vpc_private_route_table.id
  subnet_id      = aws_subnet.monitoring_private_subnet.id
}