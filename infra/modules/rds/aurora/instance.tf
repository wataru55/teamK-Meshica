# Aurora Instances
resource "aws_rds_cluster_instance" "aurora" {
  count = var.instance_count

  identifier         = "${local.cluster_identifier}-instance-${count.index + 1}"
  cluster_identifier = aws_rds_cluster.aurora.id
  instance_class     = var.instance_class
  engine             = aws_rds_cluster.aurora.engine
  engine_version     = aws_rds_cluster.aurora.engine_version

  db_subnet_group_name = aws_db_subnet_group.aurora.name

  # Performance Insights
  performance_insights_enabled = var.performance_insights_enabled

  # Monitoring
  monitoring_interval = 0

  # Tags
  tags = merge(local.tags, {
    Name = "${local.cluster_identifier}-instance-${count.index + 1}"
  })
}
