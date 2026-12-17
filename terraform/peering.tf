# Private link between the two VPCs
resource "aws_vpc_peering_connection" "app_data" {
  vpc_id      = aws_vpc.app.id  # the side that asks
  peer_vpc_id = aws_vpc.data.id # the side that accepts
  auto_accept = true            # works because both VPCs are in your account and region

  tags = { Name = "${var.project_name}-app-data" }
}

# App side: how to reach the data VPC
resource "aws_route" "app_to_data" {
  route_table_id            = aws_route_table.app_private.id
  destination_cidr_block    = var.data_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.app_data.id
}

# Data side: how replies get back to the app VPC
resource "aws_route" "data_to_app" {
  route_table_id            = aws_route_table.data_private.id
  destination_cidr_block    = var.app_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.app_data.id
}
