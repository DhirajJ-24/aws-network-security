output "vpc_ids" {
  description = "IDs of the two VPCs"
  value = {
    app  = aws_vpc.app.id
    data = aws_vpc.data.id
  }
}

output "subnets" {
  description = "ID, zone and IP range of each subnet"
  value = {
    for name, s in aws_subnet.this : name => {
      id   = s.id
      az   = s.availability_zone
      cidr = s.cidr_block
    }
  }
}

output "nat_public_ip" {
  description = "Public IP that app server traffic comes from"
  value       = aws_eip.nat.public_ip
}

output "peering_status" {
  description = "Should be active"
  value       = aws_vpc_peering_connection.app_data.accept_status
}
