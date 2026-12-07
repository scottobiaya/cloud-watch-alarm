
# Dedicated VPC
resource "aws_vpc" "monitoring_vpc" {
  cidr_block           = "10.50.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "cloudwatch-monitoring-vpc"
  }
}

# Public subnet
resource "aws_subnet" "monitoring_public" {
  vpc_id                  = aws_vpc.monitoring_vpc.id
  cidr_block              = "10.50.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "cloudwatch-monitoring-public-subnet"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "monitoring_igw" {
  vpc_id = aws_vpc.monitoring_vpc.id

  tags = {
    Name = "cloudwatch-monitoring-igw"
  }
}

# Public route table
resource "aws_route_table" "monitoring_public_rt" {
  vpc_id = aws_vpc.monitoring_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.monitoring_igw.id
  }

  tags = {
    Name = "cloudwatch-monitoring-public-rt"
  }
}

# Associate subnet with route table
resource "aws_route_table_association" "monitoring_public_assoc" {
  subnet_id      = aws_subnet.monitoring_public.id
  route_table_id = aws_route_table.monitoring_public_rt.id
}

# Security group
resource "aws_security_group" "monitoring_sg" {
  name        = "cloudwatch-monitoring-sg"
  description = "Outbound access for SSM management"
  vpc_id      = aws_vpc.monitoring_vpc.id

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "cloudwatch-monitoring-sg"
  }
}
