variable "service_name" {
  type        = string
  description = "サービス名"
}

variable "env" {
  type        = string
  description = "環境識別子"
}

variable "vpc_id" {
  type        = string
  description = "Valkey security group が所属する VPC ID"
}

variable "subnet_ids" {
  type        = list(string)
  description = "Valkey を配置する private subnet ID list"
}

variable "allowed_security_group_ids" {
  type        = list(string)
  description = "Valkey への接続を許可する source security group IDs"
  default     = []
}

variable "node_type" {
  type        = string
  description = "ElastiCache node type"
  default     = "cache.t4g.small"
}

variable "engine_version" {
  type        = string
  description = "Valkey engine version"
  default     = "7.2"
}

variable "port" {
  type        = number
  description = "Valkey port"
  default     = 6379
}

variable "num_cache_clusters" {
  type        = number
  description = "Replication group 内の cache cluster 数。single node は 1"
  default     = 1

  validation {
    condition     = var.num_cache_clusters >= 1
    error_message = "num_cache_clusters must be at least 1."
  }
}

variable "automatic_failover_enabled" {
  type        = bool
  description = "automatic failover を有効にするか"
  default     = false
}

variable "multi_az_enabled" {
  type        = bool
  description = "Multi-AZ を有効にするか"
  default     = false
}

variable "at_rest_encryption_enabled" {
  type        = bool
  description = "保存時暗号化を有効にするか"
  default     = true
}

variable "transit_encryption_enabled" {
  type        = bool
  description = "転送時暗号化を有効にするか"
  default     = true
}

variable "apply_immediately" {
  type        = bool
  description = "変更を即時適用するか"
  default     = true
}

variable "auto_minor_version_upgrade" {
  type        = bool
  description = "minor version の自動更新を有効にするか"
  default     = true
}

variable "maintenance_window" {
  type        = string
  description = "maintenance window"
  default     = "sun:18:00-sun:19:00"
}

variable "additional_tags" {
  type        = map(string)
  description = "追加 tags"
  default     = {}
}
