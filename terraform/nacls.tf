locals {
  anywhere      = "0.0.0.0/0"
  app_private_a = local.subnets["app-private-a"].cidr
  app_private_b = local.subnets["app-private-b"].cidr

  nacls = {
    app-public   = { vpc_id = aws_vpc.app.id, subnets = ["app-public-a", "app-public-b"] }
    app-private  = { vpc_id = aws_vpc.app.id, subnets = ["app-private-a", "app-private-b"] }
    data-private = { vpc_id = aws_vpc.data.id, subnets = ["data-private-a", "data-private-b"] }
  }

  # One line per rule. Anything not listed is denied.
  # Ports 32768-60999 are the reply ports Linux uses.
  nacl_rules = {
    # App public subnets: traffic passing through the NAT Gateway
    app-public-in-https    = { nacl = "app-public", egress = false, number = 100, cidr = var.app_vpc_cidr, from = 443, to = 443 }
    app-public-in-replies  = { nacl = "app-public", egress = false, number = 110, cidr = local.anywhere, from = 1024, to = 65535 }
    app-public-out-https   = { nacl = "app-public", egress = true, number = 100, cidr = local.anywhere, from = 443, to = 443 }
    app-public-out-replies = { nacl = "app-public", egress = true, number = 110, cidr = var.app_vpc_cidr, from = 32768, to = 60999 }

    # App private subnets: the app server
    app-private-in-replies = { nacl = "app-private", egress = false, number = 100, cidr = local.anywhere, from = 32768, to = 60999 }
    app-private-out-https  = { nacl = "app-private", egress = true, number = 100, cidr = local.anywhere, from = 443, to = 443 }
    app-private-out-data   = { nacl = "app-private", egress = true, number = 110, cidr = var.data_vpc_cidr, from = 8080, to = 8080 }

    # Data private subnets: the data server and SSM endpoints
    data-private-in-app-a         = { nacl = "data-private", egress = false, number = 100, cidr = local.app_private_a, from = 8080, to = 8080 }
    data-private-in-app-b         = { nacl = "data-private", egress = false, number = 110, cidr = local.app_private_b, from = 8080, to = 8080 }
    data-private-in-https         = { nacl = "data-private", egress = false, number = 120, cidr = var.data_vpc_cidr, from = 443, to = 443 }
    data-private-in-replies       = { nacl = "data-private", egress = false, number = 130, cidr = var.data_vpc_cidr, from = 32768, to = 60999 }
    data-private-out-app-a        = { nacl = "data-private", egress = true, number = 100, cidr = local.app_private_a, from = 32768, to = 60999 }
    data-private-out-app-b        = { nacl = "data-private", egress = true, number = 110, cidr = local.app_private_b, from = 32768, to = 60999 }
    data-private-out-https        = { nacl = "data-private", egress = true, number = 120, cidr = var.data_vpc_cidr, from = 443, to = 443 }
    data-private-out-data-replies = { nacl = "data-private", egress = true, number = 130, cidr = var.data_vpc_cidr, from = 32768, to = 60999 }
  }
}

# One network ACL for each subnet type
resource "aws_network_acl" "this" {
  for_each = local.nacls

  vpc_id     = each.value.vpc_id
  subnet_ids = [for name in each.value.subnets : aws_subnet.this[name].id]

  tags = { Name = "${var.project_name}-${each.key}" }
}

# Creates one rule for each line in the list above
resource "aws_network_acl_rule" "this" {
  for_each = local.nacl_rules

  network_acl_id = aws_network_acl.this[each.value.nacl].id
  egress         = each.value.egress
  rule_number    = each.value.number
  rule_action    = "allow"
  protocol       = "tcp"
  cidr_block     = each.value.cidr
  from_port      = each.value.from
  to_port        = each.value.to
}
