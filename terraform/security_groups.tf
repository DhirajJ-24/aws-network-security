# --- The three groups ---

resource "aws_security_group" "app" {
  name        = "${var.project_name}-app-sg"
  description = "App server"
  vpc_id      = aws_vpc.app.id

  tags = { Name = "${var.project_name}-app-sg" }
}

resource "aws_security_group" "data" {
  name        = "${var.project_name}-data-sg"
  description = "Data server"
  vpc_id      = aws_vpc.data.id

  tags = { Name = "${var.project_name}-data-sg" }
}

resource "aws_security_group" "endpoint" {
  name        = "${var.project_name}-endpoint-sg"
  description = "SSM endpoints in the data VPC"
  vpc_id      = aws_vpc.data.id

  tags = { Name = "${var.project_name}-endpoint-sg" }
}

# --- App server: nothing in, two ways out ---

resource "aws_vpc_security_group_egress_rule" "app_https" {
  security_group_id = aws_security_group.app.id
  description       = "HTTPS to the internet"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "app_to_data" {
  security_group_id            = aws_security_group.app.id
  description                  = "Data service"
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
  referenced_security_group_id = aws_security_group.data.id

  # The other VPC's group can only be used once peering is active
  depends_on = [aws_vpc_peering_connection.app_data]
}

# --- Data server: 8080 in from the app server, 443 out to the endpoints ---

resource "aws_vpc_security_group_ingress_rule" "data_from_app" {
  security_group_id            = aws_security_group.data.id
  description                  = "Data service from the app server"
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
  referenced_security_group_id = aws_security_group.app.id

  depends_on = [aws_vpc_peering_connection.app_data]
}

resource "aws_vpc_security_group_egress_rule" "data_to_endpoint" {
  security_group_id            = aws_security_group.data.id
  description                  = "Session Manager"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.endpoint.id
}

# --- SSM endpoints: 443 in from the data server, nothing out ---

resource "aws_vpc_security_group_ingress_rule" "endpoint_from_data" {
  security_group_id            = aws_security_group.endpoint.id
  description                  = "Session Manager from the data server"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.data.id
}

# --- Default groups: listing no rules removes them all ---

resource "aws_default_security_group" "app" {
  vpc_id = aws_vpc.app.id

  tags = { Name = "${var.project_name}-app-default-unused" }
}

resource "aws_default_security_group" "data" {
  vpc_id = aws_vpc.data.id

  tags = { Name = "${var.project_name}-data-default-unused" }
}
