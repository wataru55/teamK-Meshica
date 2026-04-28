variable "service_name" {
  type        = string
  description = "サービス名"
}

variable "env" {
  type        = string
  description = "環境識別子"
}

variable "route53_zone_name" {
  type        = string
  description = "既存の Route53 パブリックホストゾーン名"
}

variable "record_name" {
  type        = string
  description = "作成するフロントドア用レコード名。ゾーン直下を使う場合は空文字"
  default     = ""
}

variable "api_origin_domain_name" {
  type        = string
  description = "API 用 CloudFront オリジンドメイン名"
}

variable "api_origin_protocol_policy" {
  type        = string
  description = "CloudFront から API オリジンへ接続する際のプロトコル"
  default     = "http-only"

  validation {
    condition     = contains(["http-only", "https-only", "match-viewer"], var.api_origin_protocol_policy)
    error_message = "api_origin_protocol_policy must be one of http-only, https-only, or match-viewer."
  }
}

variable "api_origin_custom_header_name" {
  type        = string
  description = "ALB 側で検証するカスタムヘッダー名"
}

variable "api_origin_custom_header_value" {
  type        = string
  description = "ALB 側で検証するカスタムヘッダー値"
  sensitive   = true
}

variable "image_path_pattern" {
  type        = string
  description = "画像配信を S3 に振り分ける CloudFront path pattern"
  default     = "/images/*"

  validation {
    condition     = startswith(var.image_path_pattern, "/")
    error_message = "image_path_pattern must start with '/'."
  }
}

variable "price_class" {
  type        = string
  description = "CloudFront の price class"
  default     = "PriceClass_200"
}

variable "bucket_force_destroy" {
  type        = bool
  description = "バケット削除時にオブジェクトを強制削除するか"
  default     = false
}

variable "image_upload_cors_allowed_origins" {
  type        = list(string)
  description = "画像 upload 用 S3 CORS allowed origins"
  default     = ["*"]
}

variable "image_cache_policy_name" {
  type        = string
  description = "画像配信用 CloudFront managed cache policy 名"
  default     = "Managed-CachingOptimized"
}

variable "waf_rate_limit" {
  type        = number
  description = "WAF の IP 単位レート制限"
  default     = 2000
}

variable "waf_enable_bot_control" {
  type        = bool
  description = "AWSManagedRulesBotControlRuleSet を有効化するか"
  default     = false
}
