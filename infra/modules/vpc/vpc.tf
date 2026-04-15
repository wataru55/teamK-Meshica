resource "aws_vpc" "vpc" {
  cidr_block = var.vpc_cidr_block

  tags = {
    Name = "${var.service_name}-${var.env}-vpc"
    Env  = var.env
  }
}