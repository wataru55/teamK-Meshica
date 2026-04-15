output "vpc_id" {
  description = "VPCのIDです"
  value       = aws_vpc.vpc.id
}

output "vpc_name" {
  description = "作成したVPCの名前です"
  value       = aws_vpc.vpc.tags["Name"]
}

output "public_subnets" {
  description = "パブリックサブネットの情報です"
  value = { for subnet in aws_subnet.public_subnets :
  subnet.availability_zone => subnet.id }
}

output "private_subnets" {
  description = "プライベートサブネットの情報です"
  value = { for subnet in aws_subnet.private_subnets :
  subnet.availability_zone => subnet.id }
}

output "private_db_subnets" {
  description = "プライベートDBサブネットの情報です"
  value = { for subnet in aws_subnet.private_db_subnets :
  subnet.availability_zone => subnet.id }
}

output "public_subnet_ids" {
  description = "パブリックサブネットIDのリスト"
  value       = [for subnet in aws_subnet.public_subnets : subnet.id]
}

output "private_subnet_ids" {
  description = "プライベートサブネットIDのリスト"
  value       = [for subnet in aws_subnet.private_subnets : subnet.id]
}

output "private_db_subnet_ids" {
  description = "プライベートDBサブネットIDのリスト"
  value       = [for subnet in aws_subnet.private_db_subnets : subnet.id]
}

output "public_route_tables" {
  description = "パブリックサブネットのルートテーブル情報です"
  value = { for route_table in aws_route_table.public_route_tables :
  route_table.tags["AvailabilityZone"] => route_table.id }
}

output "private_route_tables" {
  description = "プライベートサブネットのルートテーブル情報です"
  value = { for route_table in aws_route_table.private_route_tables :
  route_table.tags["AvailabilityZone"] => route_table.id }
}