resource "aws_subnet" "public_subnets" {
  for_each   = toset(var.subnet_cidrs.public)
  cidr_block = each.key
  vpc_id     = aws_vpc.vpc.id

  availability_zone = data.aws_availability_zones.availability_zones.names[
  index(var.subnet_cidrs.public, each.key) % local.number_of_availability_zones]

  tags = {
    Name = "${var.service_name}-${var.env}-public-subnet-${index(var.subnet_cidrs.public, each.key) + 1}"
    Env  = var.env
    Type = "public"
    AvailabilityZone = data.aws_availability_zones.availability_zones.names[
    index(var.subnet_cidrs.public, each.key) % local.number_of_availability_zones]
  }
}

resource "aws_subnet" "private_subnets" {
  for_each   = toset(var.subnet_cidrs.private)
  cidr_block = each.key
  vpc_id     = aws_vpc.vpc.id

  availability_zone = data.aws_availability_zones.availability_zones.names[
    index(var.subnet_cidrs.private, each.key) %
  local.number_of_availability_zones]

  tags = {
    Name = "${var.service_name}-${var.env}-private-subnet-${index(var.subnet_cidrs.private, each.key) + 1}"
    Env  = var.env
    Type = "private"
  }
}

resource "aws_subnet" "private_db_subnets" {
  for_each   = toset(var.subnet_cidrs.private_db)
  cidr_block = each.key
  vpc_id     = aws_vpc.vpc.id

  availability_zone = data.aws_availability_zones.availability_zones.names[
    index(var.subnet_cidrs.private_db, each.key) %
  local.number_of_availability_zones]

  tags = {
    Name = "${var.service_name}-${var.env}-private-db-subnet-${index(var.subnet_cidrs.private_db, each.key) + 1}"
    Env  = var.env
    Type = "private_db"
  }
}