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
  default     = ""
}

variable "existing_alb_certificate_arn" {
  type        = string
  description = "既存の ACM 証明書 ARN。指定した場合はこの ARN を優先して利用"
  default     = ""
}

variable "frontdoor_record_name" {
  type        = string
  description = "統一フロントドアを公開するサブドメイン"
  default     = "api-dev"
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
  default     = true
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
  default     = "meshica-dev"
}

variable "auth_api_auth_provider" {
  type        = string
  description = "API 認証方式。cognito か stub を指定"
  default     = "cognito"
}

variable "loadtest_go_desired_count" {
  type        = number
  description = "負荷試験用 Go API ECS service の desired count。stub 認証のため通常は 0、試験時だけ 1 以上にする"
  default     = 0
}

variable "enable_loadtest_generator_ec2" {
  type        = bool
  description = "負荷試験用 load generator EC2 を作成するか。通常は false、試験時だけ true にする"
  default     = false
}

variable "loadtest_generator_instance_type" {
  type        = string
  description = "負荷試験用 load generator EC2 の instance type"
  default     = "c7i.large"
}

variable "loadtest_generator_key_name" {
  type        = string
  description = "負荷試験用 load generator EC2 に割り当てる EC2 Key Pair 名。SSM のみで接続する場合は空文字"
  default     = ""
}

variable "loadtest_generator_root_volume_size" {
  type        = number
  description = "負荷試験用 load generator EC2 の root volume size in GiB"
  default     = 32
}

variable "loadtest_artifact_bucket_name" {
  type        = string
  description = "負荷試験 runner artifact を置く S3 bucket 名"
  default     = "meshica-dev-image-assets"
}

variable "loadtest_artifact_prefix" {
  type        = string
  description = "負荷試験 runner artifact を置く S3 prefix"
  default     = "loadtest-artifacts/dev"
}

variable "cognito_login_callback_urls" {
  type        = list(string)
  description = "Cognito Hosted UI の login callback URLs"
  default = [
    "http://localhost:3000/api/auth/callback",
    "https://develop.d2a24vms0rwvgi.amplifyapp.com/api/auth/callback",
    "https://dev.tech11-handson.ca26.ca-developers.io/auth/callback",
    "meshica-dev://auth/callback",
  ]
}

variable "cognito_logout_callback_urls" {
  type        = list(string)
  description = "Cognito Hosted UI の logout callback URLs"
  default = [
    "http://localhost:3000/api/auth/logout",
    "https://dev.tech11-handson.ca26.ca-developers.io/auth/logout",
    "meshica-dev://auth/logout",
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
  default     = "meshica-dev-perman-oidc-credentials"
}

variable "cognito_oidc_credentials_enabled" {
  type        = bool
  description = "Secrets Manager に投入済みの Perman OIDC credentials を読み取って Cognito Identity Provider を有効化するか"
  default     = true
}

variable "cognito_oidc_authorize_scopes" {
  type        = string
  description = "Perman OIDC に要求する scope をスペース区切りで指定"
  default     = "openid email profile"
}

locals {
  normalized_route53_zone_name = var.route53_zone_name == "" ? "" : "${trimsuffix(var.route53_zone_name, ".")}."
}
