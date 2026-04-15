# DB Subnet Group
resource "aws_db_subnet_group" "aurora" {
  name        = "${var.service_name}-${var.env}-aurora-subnet-group"
  description = "Subnet group for Aurora ${var.service_name}-${var.env}"
  subnet_ids  = var.subnet_ids

  tags = merge(local.tags, {
    Name = "${var.service_name}-${var.env}-aurora-subnet-group"
  })
}
