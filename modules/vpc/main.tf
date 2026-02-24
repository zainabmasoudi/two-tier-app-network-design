# Create the VPC
resource "aws_vpc" "ha_vpc" {
  cidr_block = var.vpc_cidr
  enable_dns_support   = true # internal DNS for RDS, EC2, loadbalancer
  enable_dns_hostnames = true # ensure instaces get DNS hostname 

  tags = {
    Name = "ha_vpc"
  }
}

# Create Internet gateway
resource "aws_internet_gateway" "igw"{
    vpc_id = aws_vpc.ha_vpc.id

    tags = {
        Name = "ha_igw"
    }
}

# Create public subnets
resource "aws_subnet" "public_subnet" {
  for_each          = var.public_subnets

  vpc_id            = aws_vpc.ha_vpc.id
  cidr_block        = each.value
  availability_zone = var.availability_zones[each.key]
  map_public_ip_on_launch = true

  tags = {
    Name = "public_subnet${each.key}"
  }
}

# Create private subnets
resource "aws_subnet" "private_subnet" {
  for_each          = var.private_subnets

  vpc_id            = aws_vpc.ha_vpc.id
  cidr_block        = each.value
  availability_zone = var.availability_zones[each.key]

  tags = {
    Name = "private_subnet${each.key}"
  }
}

# Elastic IP for NAT
resource "aws_eip" "nat_eip" {
    domain = "vpc"
}

# Creating NAT gateway in the first public subnet
resource "aws_nat_gateway" "nat" {
    allocation_id   = aws_eip.nat_eip.id
    subnet_id       = values(aws_subnet.public_subnet)[0].id

    tags = {
        Name = "ha_nat"
    }
    depends_on = [aws_internet_gateway.igw] # ensure IGW is created first
}

# Creating public route table
resource "aws_route_table" "public_rt" {
    vpc_id    = aws_vpc.ha_vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }

    tags = {
        Name = "public_rt"
    }
}

# Link route table to the public subnets
resource "aws_route_table_association" "public_assoc" {
    for_each   = aws_subnet.public_subnet

    subnet_id  = each.value.id
    route_table_id  = aws_route_table.public_rt.id
}

# Creating private route table 
resource "aws_route_table" "private_rt" {
    vpc_id = aws_vpc.ha_vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.nat.id
    }

    tags = {
        Name = "private_rt"
    }
}

# Link route table  to the private subnets
resource "aws_route_table_association" "private_assoc" {
    for_each       = aws_subnet.private_subnet

    subnet_id      = each.value.id
    route_table_id = aws_route_table.private_rt.id


}