terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.27.0"
    }
  }
}

provider "aws" {
  # Configuration options
}

# Create a VPC
resource "aws_vpc" "muriellevpc" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"
  enable_dns_hostnames = true

  tags = {
    Name = "muriellevpc"
  }
}

# Create subnets
resource "aws_subnet" "muriellesubnets_1" {
  vpc_id     = aws_vpc.muriellevpc.id                                     
  cidr_block = "10.0.0.0/20"
  availability_zone = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "muriellesubnet"
  }
}

  resource "aws_subnet" "muriellesubnets_2" {
  vpc_id     = aws_vpc.muriellevpc.id
  cidr_block = "10.0.16.0/20"
  availability_zone = "us-east-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "muriellesubnet"
  }
}
resource "aws_subnet" "muriellesubnets_3" {
  vpc_id     = aws_vpc.muriellevpc.id
  cidr_block = "10.0.32.0/20"
  availability_zone = "us-east-1c"
  map_public_ip_on_launch = true

  tags = {
    Name = "muriellesubnet"
  }
}

# Create internet gateway
resource "aws_internet_gateway" "muriellegw" {
  vpc_id = aws_vpc.muriellevpc.id

  tags = {
    Name = "muriellegw"
  }
}

# Create a route table
resource "aws_route_table" "murielleroutetable" {
  vpc_id = aws_vpc.muriellevpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.muriellegw.id
  }

  route {
    cidr_block        = "10.0.0.0/16"
    gateway_id = "local"
  }

  tags = {
    Name = "murielleroutetable"
  }
}
#Create EKS
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = "murielle_eks"
  kubernetes_version = "1.33"

  # Optional
  endpoint_public_access = true

  # Optional: Adds the current caller identity as an administrator via cluster access entry
  enable_cluster_creator_admin_permissions = true

  compute_config = {
    enabled    = true
    node_pools = ["general-purpose"]
  }

  vpc_id     = aws_vpc.muriellevpc.id
  subnet_ids = [
      aws_subnet.muriellesubnets_1.id,
      aws_subnet.muriellesubnets_2.id,
      aws_subnet.muriellesubnets_3.id
    ]
  }
