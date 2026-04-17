resource "aws_route_table" "public_route_tables" {
  for_each = aws_subnet.public_subnets
  vpc_id   = aws_vpc.vpc.id

  tags = {
    Name             = "${var.service_name}-${var.env}-${each.value.availability_zone}-public-route-table"
    AvailabilityZone = each.value.availability_zone
    Scope            = "public"
  }
}

# パブリックサブネットのデフォルトルート
resource "aws_route" "public_default_route" {
  for_each       = aws_subnet.public_subnets
  route_table_id = aws_route_table.public_route_tables[each.key].id

  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

# パブリックサブネットとパブリックサブネット用のルートテーブルのひも付け
resource "aws_route_table_association" "public_route_table_associations" {
  for_each       = aws_subnet.public_subnets
  route_table_id = aws_route_table.public_route_tables[each.key].id
  subnet_id      = each.value.id
}


## private route table
resource "aws_route_table" "private_route_tables" {
  for_each = aws_subnet.private_subnets
  vpc_id   = aws_vpc.vpc.id

  tags = {
    Name             = "${var.service_name}-${var.env}-${each.value.availability_zone}-private-route-table"
    AvailabilityZone = each.value.availability_zone
    Scope            = "private"
  }
}

# プライベートサブネット用のデフォルトルート設定
resource "aws_route" "private_default_route" {
  for_each       = aws_subnet.private_subnets
  route_table_id = aws_route_table.private_route_tables[each.key].id

  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.nat_gateways[
  var.nat_gateway_mode == "single" ? local.primary_nat_gateway_az : each.value.availability_zone].id
}

# プライベートサブネットとプライベートサブネット用のルートテーブルのひも付け
resource "aws_route_table_association" "private_route_table_associations" {
  for_each       = aws_subnet.private_subnets
  route_table_id = aws_route_table.private_route_tables[each.key].id
  subnet_id      = each.value.id
}


## private_db route table (RDS用 - インターネット接続不要)
resource "aws_route_table" "private_db_route_tables" {
  for_each = aws_subnet.private_db_subnets
  vpc_id   = aws_vpc.vpc.id

  tags = {
    Name             = "${var.service_name}-${var.env}-${each.value.availability_zone}-private-db-route-table"
    AvailabilityZone = each.value.availability_zone
    Scope            = "private_db"
  }
}

# プライベートDBサブネットとルートテーブルのひも付け
resource "aws_route_table_association" "private_db_route_table_associations" {
  for_each       = aws_subnet.private_db_subnets
  route_table_id = aws_route_table.private_db_route_tables[each.key].id
  subnet_id      = each.value.id
}
