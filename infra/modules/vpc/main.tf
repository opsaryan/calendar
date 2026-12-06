data "aws_availability_zones" "avalability" {
}

resource "aws_vpc" "k8s_vpc" {
  cidr_block = var.vpc_cidr
  tags = {
    Name = "${var.project_name}-${var.environment}-vpc"
  }
}

resource "aws_internet_gateway" "k8s_internet_gateway" {
  vpc_id = aws_vpc.k8s_vpc.id
  tags = {
    Name = "${var.project_name}-${var.environment}-igw"
  }
}

resource "aws_nat_gateway" "k8s_nat_gateway" {
  vpc_id = aws_vpc.k8s_vpc.id
  tags = {
    Name = "${var.project_name}-${var.environment}-ng"
  }
}

resource "aws_route_table" "k8s_vpc_route_table_public" {
  vpc_id = aws_vpc.k8s_vpc.id

  route = [{
    cidr_block = var.vpc_cidr
    gateway_id = "local"
    },
    {
      cidr_block = "0.0.0.0/0"
      gateway_id = aws_internet_gateway.k8s_internet_gateway.id
  }]

  tags = {
    Name = "${var.project_name}-${var.environment}-rtpu"
  }
}

resource "aws_route_table" "k8s_vpc_route_table_private" {
  vpc_id = aws_vpc.k8s_vpc.id

  route = [{
    cidr_block = var.vpc_cidr
    gateway_id = "local"
    }, {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.k8s_nat_gateway.id
  }]

  tags = {
    Name = "${var.project_name}-${var.environment}-rtpr"
  }
}

resource "aws_subnet" "k8s_private_subnet_1" {
  vpc_id     = aws_vpc.k8s_vpc.id
  cidr_block = var.private_subnets[0]

  tags = {
    Name = "${var.project_name}-${var.environment}-prs1"
  }
}

resource "aws_subnet" "k8s_private_subnet_2" {
  vpc_id     = aws_vpc.k8s_vpc.id
  cidr_block = var.private_subnets[1]

  tags = {
    Name = "${var.project_name}-${var.environment}-prs2"
  }
}

resource "aws_subnet" "k8s_public_subnet_1" {
  vpc_id     = aws_vpc.k8s_vpc.id
  cidr_block = var.public_subnets[0]

  tags = {
    Name = "${var.project_name}-${var.environment}-pus1"
  }
}

resource "aws_subnet" "k8s_public_subnet_2" {
  vpc_id     = aws_vpc.k8s_vpc.id
  cidr_block = var.public_subnets[1]

  tags = {
    Name = "${var.project_name}-${var.environment}-pus2"
  }
}
