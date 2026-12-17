# App VPC: has public and private subnets
resource "aws_vpc" "app" {
  cidr_block           = var.app_vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${var.project_name}-app" }
}

# Data VPC: private only, with no internet gateway
resource "aws_vpc" "data" {
  cidr_block           = var.data_vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${var.project_name}-data" }
}

locals {
  subnets = {
    app-public-a   = { vpc_id = aws_vpc.app.id, az = "a", cidr = "10.10.1.0/24" }
    app-public-b   = { vpc_id = aws_vpc.app.id, az = "b", cidr = "10.10.2.0/24" }
    app-private-a  = { vpc_id = aws_vpc.app.id, az = "a", cidr = "10.10.11.0/24" }
    app-private-b  = { vpc_id = aws_vpc.app.id, az = "b", cidr = "10.10.12.0/24" }
    data-private-a = { vpc_id = aws_vpc.data.id, az = "a", cidr = "10.20.11.0/24" }
    data-private-b = { vpc_id = aws_vpc.data.id, az = "b", cidr = "10.20.12.0/24" }
  }
}

# Creates one subnet for each line in the list above
resource "aws_subnet" "this" {
  for_each = local.subnets

  vpc_id            = each.value.vpc_id
  cidr_block        = each.value.cidr
  availability_zone = "${var.aws_region}${each.value.az}"

  tags = { Name = "${var.project_name}-${each.key}" }
}

# The app VPC's connection to the internet
resource "aws_internet_gateway" "app" {
  vpc_id = aws_vpc.app.id

  tags = { Name = "${var.project_name}-igw" }
}
