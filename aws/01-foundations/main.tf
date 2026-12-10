
resource "aws_vpc" "secureops" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "secureops-lab-vpc"
  }
}

# Public-designated subnet — Availability Zone A
resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.secureops.id
  cidr_block              = "10.20.1.0/24"
  availability_zone       = var.availability_zones[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "secureops-public-a"
    Tier = "Public"
  }
}

# Public-designated subnet — Availability Zone B
resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.secureops.id
  cidr_block              = "10.20.2.0/24"
  availability_zone       = var.availability_zones[1]
  map_public_ip_on_launch = false

  tags = {
    Name = "secureops-public-b"
    Tier = "Public"
  }
}

# Private subnet — Availability Zone A
resource "aws_subnet" "private_a" {
  vpc_id                  = aws_vpc.secureops.id
  cidr_block              = "10.20.11.0/24"
  availability_zone       = var.availability_zones[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "secureops-private-a"
    Tier = "Private"
  }
}

# Private subnet — Availability Zone B
resource "aws_subnet" "private_b" {
  vpc_id                  = aws_vpc.secureops.id
  cidr_block              = "10.20.12.0/24"
  availability_zone       = "us-east-2b"
  map_public_ip_on_launch = false

  tags = {
    Name = "secureops-private-b"
    Tier = "Private"
  }
}
