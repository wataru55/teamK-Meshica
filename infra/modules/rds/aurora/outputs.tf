# Cluster outputs
output "cluster_id" {
  description = "Aurora クラスターID"
  value       = aws_rds_cluster.aurora.id
}

output "cluster_arn" {
  description = "Aurora クラスターARN"
  value       = aws_rds_cluster.aurora.arn
}

output "cluster_identifier" {
  description = "Aurora クラスター識別子"
  value       = aws_rds_cluster.aurora.cluster_identifier
}

# Endpoint outputs
output "cluster_endpoint" {
  description = "Writerエンドポイント"
  value       = aws_rds_cluster.aurora.endpoint
}

output "cluster_reader_endpoint" {
  description = "Readerエンドポイント"
  value       = aws_rds_cluster.aurora.reader_endpoint
}

output "port" {
  description = "データベースポート"
  value       = aws_rds_cluster.aurora.port
}

# Database info
output "database_name" {
  description = "デフォルトデータベース名"
  value       = aws_rds_cluster.aurora.database_name
}

output "master_username" {
  description = "マスターユーザー名"
  value       = aws_rds_cluster.aurora.master_username
}

# Security
output "security_group_id" {
  description = "AuroraセキュリティグループID"
  value       = aws_security_group.aurora.id
}

# Secrets Manager
output "master_password_secret_arn" {
  description = "マスターパスワードを格納したSecrets ManagerシークレットのARN"
  value       = aws_secretsmanager_secret.db_master_password.arn
}

output "master_password_secret_name" {
  description = "マスターパスワードを格納したSecrets Managerシークレット名"
  value       = aws_secretsmanager_secret.db_master_password.name
}

# Instance outputs
output "instance_ids" {
  description = "Aurora インスタンスIDのリスト"
  value       = [for instance in aws_rds_cluster_instance.aurora : instance.id]
}

output "instance_arns" {
  description = "Aurora インスタンスARNのリスト"
  value       = [for instance in aws_rds_cluster_instance.aurora : instance.arn]
}

output "instance_endpoints" {
  description = "Aurora インスタンスエンドポイントのリスト"
  value       = [for instance in aws_rds_cluster_instance.aurora : instance.endpoint]
}
