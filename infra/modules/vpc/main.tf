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
