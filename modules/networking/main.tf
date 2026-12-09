resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name    = "${var.project_name}-vpc"
    Project = var.project_name
  }
}



resource "aws_subnet" "main" {
  for_each = var.subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.value.availability_zone
  map_public_ip_on_launch = each.value.public

  tags = {
    Name    = "${var.project_name}-${each.key}"
    Project = var.project_name
  }
}



resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name    = "${var.project_name}-igw"
    Project = var.project_name
  }
}



resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name    = "${var.project_name}-public-rt"
    Project = var.project_name
  }
}



resource "aws_route_table_association" "public" {
  for_each = {
    for key, subnet_config in var.subnets :
    key => aws_subnet.main[key].id
    if subnet_config.public
  }
  subnet_id      = each.value
  route_table_id = aws_route_table.public.id
}



resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.main.id
  }

  tags = {
    Name    = "${var.project_name}-private-rt"
    Project = var.project_name
  }
}



resource "aws_route_table_association" "private" {
  for_each = {
    for key, subnet_config in var.subnets :
    key => aws_subnet.main[key].id
    if !subnet_config.public
  }
  subnet_id      = each.value
  route_table_id = aws_route_table.private.id
}



resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name    = "${var.project_name}-nat-ip"
    Project = var.project_name
  }
}



resource "aws_nat_gateway" "main" {
  depends_on    = [aws_internet_gateway.main]
  allocation_id = aws_eip.nat.allocation_id
  subnet_id     = aws_subnet.main[var.nat_subnet].id

  tags = {
    Name    = "${var.project_name}-nat-gw"
    Project = var.project_name
  }

  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
}