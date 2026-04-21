# Common variables
variable "service_name" {
  type        = string
  description = "サービス名"
}

variable "env" {
  type        = string
  description = "環境識別子 (dev, stg, prod)"
}

# VPC / Network
variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_ids" {
  type        = list(string)
  description = "DBサブネットIDのリスト"
}

# Aurora Engine
variable "engine" {
  type        = string
  description = "Auroraエンジン (aurora-mysql or aurora-postgresql)"
  default     = "aurora-mysql"

  validation {
    condition     = contains(["aurora-mysql", "aurora-postgresql"], var.engine)
    error_message = "Engine must be aurora-mysql or aurora-postgresql."
  }
}

variable "engine_version" {
  type        = string
  description = "エンジンバージョン"
  default     = "8.0.mysql_aurora.3.05.2"
}

# Database
variable "database_name" {
  type        = string
  description = "デフォルトデータベース名"
  default     = "app"
}

variable "master_username" {
  type        = string
  description = "マスターユーザー名"
  default     = "admin"
}

# Serverless v2 Scaling
variable "serverless_min_capacity" {
  type        = number
  description = "Serverless v2 最小ACU (0-128)"
  default     = 0.5

  validation {
    condition     = var.serverless_min_capacity >= 0 && var.serverless_min_capacity <= 128
    error_message = "Min capacity must be between 0 and 128."
  }
}

variable "serverless_max_capacity" {
  type        = number
  description = "Serverless v2 最大ACU (0.5-128)"
  default     = 1

  validation {
    condition     = var.serverless_max_capacity >= 0.5 && var.serverless_max_capacity <= 128
    error_message = "Max capacity must be between 0.5 and 128."
  }
}

# Instance
variable "instance_count" {
  type        = number
  description = "インスタンス数 (dev: 1, prod: 2+推奨)"
  default     = 1

  validation {
    condition     = var.instance_count >= 1
    error_message = "Instance count must be at least 1."
  }
}

variable "instance_class" {
  type        = string
  description = "インスタンスクラス (Serverless v2は db.serverless)"
  default     = "db.serverless"
}

# Security
variable "allowed_security_group_ids" {
  type        = list(string)
  description = "DBへのアクセスを許可するセキュリティグループIDのリスト"
  default     = []
}

variable "allowed_cidr_blocks" {
  type        = list(string)
  description = "DBへのアクセスを許可するCIDRブロックのリスト"
  default     = []
}

# Backup / Maintenance
variable "backup_retention_period" {
  type        = number
  description = "バックアップ保持期間（日）"
  default     = 7
}

variable "preferred_backup_window" {
  type        = string
  description = "バックアップウィンドウ (UTC)"
  default     = "03:00-04:00"
}

variable "preferred_maintenance_window" {
  type        = string
  description = "メンテナンスウィンドウ (UTC)"
  default     = "sun:04:00-sun:05:00"
}

# Deletion
variable "skip_final_snapshot" {
  type        = bool
  description = "削除時に最終スナップショットをスキップするか"
  default     = false
}

variable "deletion_protection" {
  type        = bool
  description = "削除保護を有効にするか"
  default     = false
}

# Performance Insights
variable "performance_insights_enabled" {
  type        = bool
  description = "Performance Insightsを有効にするか"
  default     = false
}

variable "enable_http_endpoint" {
  type        = bool
  description = "Aurora Data API (HTTP endpoint) を有効にするか"
  default     = false
}

# Encryption
variable "storage_encrypted" {
  type        = bool
  description = "ストレージ暗号化を有効にするか"
  default     = true
}

variable "kms_key_id" {
  type        = string
  description = "KMSキーID (空の場合はAWSマネージドキーを使用)"
  default     = ""
}

# Additional tags
variable "additional_tags" {
  type        = map(string)
  description = "追加タグ"
  default     = {}
}
