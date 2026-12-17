# Fixed public IP for the NAT Gateway
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = { Name = "${var.project_name}-nat" }
}

# Lets private app servers reach the internet, but not the other way round
resource "aws_nat_gateway" "app" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.this["app-public-a"].id

  tags = { Name = "${var.project_name}-nat" }

  depends_on = [aws_internet_gateway.app]
}

# Route tables. AWS adds the "local" route to each one automatically.
resource "aws_route_table" "app_public" {
  vpc_id = aws_vpc.app.id

  tags = { Name = "${var.project_name}-app-public" }
}

resource "aws_route_table" "app_private" {
  vpc_id = aws_vpc.app.id

  tags = { Name = "${var.project_name}-app-private" }
}

# No internet route is added to this one
resource "aws_route_table" "data_private" {
  vpc_id = aws_vpc.data.id

  tags = { Name = "${var.project_name}-data-private" }
}

# Public subnets go straight to the internet gateway
resource "aws_route" "app_public_internet" {
  route_table_id         = aws_route_table.app_public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.app.id
}

# Private app subnets go out through the NAT Gateway
resource "aws_route" "app_private_nat" {
  route_table_id         = aws_route_table.app_private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.app.id
}

# Connects each subnet to its route table
resource "aws_route_table_association" "this" {
  for_each = {
    app-public-a   = aws_route_table.app_public.id
    app-public-b   = aws_route_table.app_public.id
    app-private-a  = aws_route_table.app_private.id
    app-private-b  = aws_route_table.app_private.id
    data-private-a = aws_route_table.data_private.id
    data-private-b = aws_route_table.data_private.id
  }

  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = each.value
}
