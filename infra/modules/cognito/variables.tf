variable "service_name" {
  type        = string
  description = "サービス名"
}

variable "env" {
  type        = string
  description = "環境名"
}

variable "domain_prefix" {
  type        = string
  description = "Cognito Hosted UI 用の domain prefix。空なら domain は作成しない"
  default     = ""
}

variable "generate_secret" {
  type        = bool
  description = "User Pool Client で client secret を生成するか"
  default     = false
}

variable "callback_urls" {
  type        = list(string)
  description = "Hosted UI の callback URLs"
  default     = []
}

variable "logout_urls" {
  type        = list(string)
  description = "Hosted UI の logout URLs"
  default     = []
}

variable "oidc_provider_name" {
  type        = string
  description = "Cognito に登録する OIDC Identity Provider 名。空なら OIDC provider は作成しない"
  default     = ""
}

variable "oidc_client_id" {
  type        = string
  description = "外部 OIDC provider の client_id"
  default     = ""
  sensitive   = true
}

variable "oidc_client_secret" {
  type        = string
  description = "外部 OIDC provider の client_secret"
  default     = ""
  sensitive   = true
}

variable "oidc_authorize_scopes" {
  type        = string
  description = "外部 OIDC provider に要求する scope をスペース区切りで指定"
  default     = "openid email profile"
}

variable "oidc_attributes_request_method" {
  type        = string
  description = "OIDC userinfo 取得時の attributes request method"
  default     = "GET"
}

variable "oidc_issuer" {
  type        = string
  description = "外部 OIDC provider の issuer"
  default     = ""
}

variable "oidc_authorization_endpoint" {
  type        = string
  description = "外部 OIDC provider の authorization endpoint"
  default     = ""
}

variable "oidc_token_endpoint" {
  type        = string
  description = "外部 OIDC provider の token endpoint"
  default     = ""
}

variable "oidc_userinfo_endpoint" {
  type        = string
  description = "外部 OIDC provider の userinfo endpoint"
  default     = ""
}

variable "oidc_jwks_uri" {
  type        = string
  description = "外部 OIDC provider の JWKS URI"
  default     = ""
}

variable "oidc_attribute_mapping" {
  type        = map(string)
  description = "OIDC claim と Cognito user attribute の mapping"
  default = {
    email       = "email"
    family_name = "family_name"
    given_name  = "given_name"
    username    = "sub"
  }
}
