variable "manage_alb_certificate" {
  type        = bool
  description = "ALB 用の ACM 証明書を Terraform で発行・検証するか"
  default     = false
}

variable "alb_domain_name" {
  type        = string
  description = "ALB に割り当てる ACM 証明書の FQDN"
  default     = ""
}

variable "route53_zone_name" {
  type        = string
  description = "DNS 検証に使う Route53 ホストゾーン名。末尾ドット付き/なしどちらでも可"
  default     = "tech11-handson.ca26.ca-developers.io"
}

variable "existing_alb_certificate_arn" {
  type        = string
  description = "既存の ACM 証明書 ARN。指定した場合はこの ARN を優先して利用"
  default     = ""
}

variable "frontdoor_record_name" {
  type        = string
  description = "統一フロントドアを公開するサブドメイン"
  default     = ""
}

variable "cloudfront_price_class" {
  type        = string
  description = "CloudFront の price class"
  default     = "PriceClass_200"
}

variable "api_origin_protocol_policy" {
  type        = string
  description = "CloudFront から ALB へ接続する際のプロトコル"
  default     = "http-only"
}

variable "waf_rate_limit" {
  type        = number
  description = "WAF の IP 単位レート制限"
  default     = 2000
}

variable "waf_enable_bot_control" {
  type        = bool
  description = "WAF で Bot Control を有効にするか"
  default     = false
}

variable "image_bucket_force_destroy" {
  type        = bool
  description = "画像バケット削除時にオブジェクトを強制削除するか"
  default     = false
}

variable "go_image_tag" {
  type        = string
  description = "Go API / match-worker の ECR image tag。prod では latest を使わず commit SHA tag を指定する"

  validation {
    condition     = trimspace(var.go_image_tag) != "" && trimspace(var.go_image_tag) != "latest"
    error_message = "go_image_tag must be a non-empty immutable tag, not latest."
  }
}

variable "python_image_tag" {
  type        = string
  description = "Python ML の ECR image tag。prod では latest を使わず commit SHA tag を指定する"

  validation {
    condition     = trimspace(var.python_image_tag) != "" && trimspace(var.python_image_tag) != "latest"
    error_message = "python_image_tag must be a non-empty immutable tag, not latest."
  }
}

variable "destination_recommender_image_tag" {
  type        = string
  description = "Destination recommender の ECR image tag。prod では latest を使わず commit SHA tag を指定する"

  validation {
    condition     = trimspace(var.destination_recommender_image_tag) != "" && trimspace(var.destination_recommender_image_tag) != "latest"
    error_message = "destination_recommender_image_tag must be a non-empty immutable tag, not latest."
  }
}

variable "topic_generator_image_tag" {
  type        = string
  description = "Topic generator の ECR image tag。prod では latest を使わず commit SHA tag を指定する"

  validation {
    condition     = trimspace(var.topic_generator_image_tag) != "" && trimspace(var.topic_generator_image_tag) != "latest"
    error_message = "topic_generator_image_tag must be a non-empty immutable tag, not latest."
  }
}

variable "enable_aurora_bastion" {
  type        = bool
  description = "Aurora 接続用の Bastion EC2 を作成するか"
  default     = false
}

variable "bastion_instance_type" {
  type        = string
  description = "Aurora 接続用 Bastion の EC2 instance type"
  default     = "t3.micro"
}

variable "bastion_key_name" {
  type        = string
  description = "Aurora 接続用 Bastion に割り当てる EC2 Key Pair 名"
  default     = ""
}

variable "bastion_allowed_ssh_cidrs" {
  type        = list(string)
  description = "Aurora 接続用 Bastion への SSH を許可する CIDR 一覧"
  default     = []
}

variable "cognito_domain_prefix" {
  type        = string
  description = "Cognito Hosted UI 用の domain prefix。不要なら空文字"
  default     = "meshica"
}

variable "auth_api_auth_provider" {
  type        = string
  description = "API 認証方式。cognito か stub を指定"
  default     = "cognito"
}

variable "cognito_login_callback_urls" {
  type        = list(string)
  description = "Cognito Hosted UI の login callback URLs"
  default = [
    "http://localhost:3000/api/auth/callback",
    "https://tech11-handson.ca26.ca-developers.io/auth/callback",
    "meshica://auth/callback",
  ]
}

variable "cognito_logout_callback_urls" {
  type        = list(string)
  description = "Cognito Hosted UI の logout callback URLs"
  default = [
    "http://localhost:3000/api/auth/logout",
    "https://tech11-handson.ca26.ca-developers.io/auth/logout",
    "meshica://auth/logout",
  ]
}

variable "cognito_generate_secret" {
  type        = bool
  description = "Cognito User Pool Client の secret を生成するか"
  default     = false
}

variable "cognito_oidc_provider_name" {
  type        = string
  description = "Cognito に登録する外部 OIDC provider 名"
  default     = "Perman"
}

variable "cognito_oidc_credentials_secret_name" {
  type        = string
  description = "Perman OIDC credentials を格納する AWS Secrets Manager secret name。JSON で client_id, client_secret を持つ想定"
  default     = "meshica-prod-perman-oidc-credentials"
}

variable "cognito_oidc_credentials_enabled" {
  type        = bool
  description = "Secrets Manager に投入済みの Perman OIDC credentials を読み取って Cognito Identity Provider を有効化するか"
  default     = false
}

variable "cognito_oidc_authorize_scopes" {
  type        = string
  description = "Perman OIDC に要求する scope をスペース区切りで指定"
  default     = "openid email profile"
}

locals {
  normalized_route53_zone_name = var.route53_zone_name == "" ? "" : "${trimsuffix(var.route53_zone_name, ".")}."
}
