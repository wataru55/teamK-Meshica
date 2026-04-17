locals {
  from_az_to_public_subnet_id = { for cidr in keys(aws_subnet.public_subnets) :
    aws_subnet.public_subnets[cidr].tags["AvailabilityZone"] =>
  aws_subnet.public_subnets[cidr].id }

  primary_nat_gateway_az = var.primary_nat_gateway_az != null ? var.primary_nat_gateway_az : sort(keys(local.from_az_to_public_subnet_id))[0]

  nat_gateway_targets = var.nat_gateway_mode == "single" ? {
    (local.primary_nat_gateway_az) = local.from_az_to_public_subnet_id[local.primary_nat_gateway_az]
  } : local.from_az_to_public_subnet_id
}

resource "aws_eip" "eips" {
  for_each = local.nat_gateway_targets
  domain   = "vpc"

  tags = {
    Name             = "${var.service_name}-${var.env}-${each.key}-eip"
    AvailabilityZone = each.key
    Usage            = "NAT"
  }
}

resource "aws_nat_gateway" "nat_gateways" {
  for_each = local.nat_gateway_targets
  # for_eachを使うと、Terraformはマップのキーを使ってリソースをインデックス化します
  # キーは、Availability Zone

  allocation_id = aws_eip.eips[each.key].allocation_id
  subnet_id     = each.value

  tags = {
    Name             = "${var.service_name}-${var.env}-${each.key}-nat-gateway"
    AvailabilityZone = each.key
  }
}
