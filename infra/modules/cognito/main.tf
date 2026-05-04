locals {
  user_pool_name        = "${var.service_name}-${var.env}-user-pool"
  user_pool_client_name = "${var.service_name}-${var.env}-app-client"
  oidc_enabled          = var.oidc_provider_name != "" && var.oidc_client_id != "" && var.oidc_client_secret != ""
  supported_identity_providers = local.oidc_enabled ? [
    "COGNITO",
    var.oidc_provider_name,
  ] : ["COGNITO"]
}

resource "aws_cognito_user_pool" "this" {
  name = local.user_pool_name

  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  password_policy {
    minimum_length                   = 8
    require_lowercase                = true
    require_numbers                  = true
    require_symbols                  = true
    require_uppercase                = true
    temporary_password_validity_days = 7
  }

  admin_create_user_config {
    allow_admin_create_user_only = false
  }

  verification_message_template {
    default_email_option = "CONFIRM_WITH_CODE"
  }
}

resource "aws_cognito_user_pool_client" "this" {
  name         = local.user_pool_client_name
  user_pool_id = aws_cognito_user_pool.this.id

  generate_secret                      = var.generate_secret
  allowed_oauth_flows_user_pool_client = length(var.callback_urls) > 0
  allowed_oauth_flows                  = length(var.callback_urls) > 0 ? ["code"] : []
  allowed_oauth_scopes                 = length(var.callback_urls) > 0 ? ["email", "openid", "profile"] : []
  callback_urls                        = var.callback_urls
  logout_urls                          = var.logout_urls
  supported_identity_providers         = local.supported_identity_providers

  explicit_auth_flows = [
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_USER_SRP_AUTH",
  ]
}

resource "aws_cognito_identity_provider" "oidc" {
  count = local.oidc_enabled ? 1 : 0

  user_pool_id  = aws_cognito_user_pool.this.id
  provider_name = var.oidc_provider_name
  provider_type = "OIDC"

  attribute_mapping = var.oidc_attribute_mapping

  provider_details = {
    attributes_request_method     = var.oidc_attributes_request_method
    attributes_url_add_attributes = "false"
    authorize_scopes              = var.oidc_authorize_scopes
    client_id                     = var.oidc_client_id
    client_secret                 = var.oidc_client_secret
    oidc_issuer                   = var.oidc_issuer
    authorize_url                 = var.oidc_authorization_endpoint
    token_url                     = var.oidc_token_endpoint
    attributes_url                = var.oidc_userinfo_endpoint
    jwks_uri                      = var.oidc_jwks_uri
  }
}

resource "aws_cognito_user_pool_domain" "this" {
  count = var.domain_prefix == "" ? 0 : 1

  domain       = var.domain_prefix
  user_pool_id = aws_cognito_user_pool.this.id
}
