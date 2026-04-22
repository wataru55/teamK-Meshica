locals {
  cluster_identifier = "${var.service_name}-${var.env}-aurora-cluster"
  db_port            = var.engine == "aurora-mysql" ? 3306 : 5432

  default_tags = {
    ServiceName = var.service_name
    Env         = var.env
  }

  tags = merge(local.default_tags, var.additional_tags)
}

# Random password for master user
resource "random_password" "master_password" {
  length           = 32
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# Secrets Manager for master password
resource "aws_secretsmanager_secret" "db_master_password" {
  name                    = "${var.service_name}-${var.env}-aurora-master-password"
  description             = "Aurora master password for ${var.service_name}-${var.env}"
  recovery_window_in_days = 7

  tags = local.tags
}

resource "aws_secretsmanager_secret_version" "db_master_password" {
  secret_id = aws_secretsmanager_secret.db_master_password.id
  secret_string = jsonencode({
    username = var.master_username
    password = random_password.master_password.result
    host     = aws_rds_cluster.aurora.endpoint
    port     = local.db_port
    dbname   = var.database_name
  })

  depends_on = [aws_rds_cluster.aurora]
}

# Security Group for Aurora
resource "aws_security_group" "aurora" {
  name        = "${var.service_name}-${var.env}-aurora-sg"
  description = "Security group for Aurora ${var.service_name}-${var.env}"
  vpc_id      = var.vpc_id

  tags = merge(local.tags, {
    Name = "${var.service_name}-${var.env}-aurora-sg"
  })
}

# Ingress rules from security groups
resource "aws_security_group_rule" "ingress_from_sg" {
  for_each = {
    for idx, sg_id in var.allowed_security_group_ids : idx => sg_id
  }

  type                     = "ingress"
  from_port                = local.db_port
  to_port                  = local.db_port
  protocol                 = "tcp"
  security_group_id        = aws_security_group.aurora.id
  source_security_group_id = each.value
  description              = "Allow access from ${each.value}"
}

# Ingress rules from CIDR blocks
resource "aws_security_group_rule" "ingress_from_cidr" {
  count = length(var.allowed_cidr_blocks) > 0 ? 1 : 0

  type              = "ingress"
  from_port         = local.db_port
  to_port           = local.db_port
  protocol          = "tcp"
  security_group_id = aws_security_group.aurora.id
  cidr_blocks       = var.allowed_cidr_blocks
  description       = "Allow access from specified CIDR blocks"
}

# Egress rule (allow all outbound)
resource "aws_security_group_rule" "egress" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.aurora.id
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "Allow all outbound"
}

# Aurora Cluster
resource "aws_rds_cluster" "aurora" {
  cluster_identifier = local.cluster_identifier
  engine             = var.engine
  engine_version     = var.engine_version

  database_name   = var.database_name
  master_username = var.master_username
  master_password = random_password.master_password.result
  enable_http_endpoint = var.enable_http_endpoint

  db_subnet_group_name   = aws_db_subnet_group.aurora.name
  vpc_security_group_ids = [aws_security_group.aurora.id]

  # Serverless v2 configuration
  serverlessv2_scaling_configuration {
    min_capacity = var.serverless_min_capacity
    max_capacity = var.serverless_max_capacity
  }

  # Backup settings
  backup_retention_period      = var.backup_retention_period
  preferred_backup_window      = var.preferred_backup_window
  preferred_maintenance_window = var.preferred_maintenance_window

  # Security settings
  storage_encrypted = var.storage_encrypted
  kms_key_id        = var.kms_key_id != "" ? var.kms_key_id : null

  # Deletion settings
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${local.cluster_identifier}-final-snapshot"
  deletion_protection       = var.deletion_protection

  # Enable CloudWatch Logs
  enabled_cloudwatch_logs_exports = var.engine == "aurora-mysql" ? ["error", "slowquery"] : ["postgresql"]

  tags = local.tags
}
