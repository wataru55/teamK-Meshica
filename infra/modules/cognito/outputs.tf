output "user_pool_id" {
  description = "Cognito User Pool ID"
  value       = aws_cognito_user_pool.this.id
}

output "user_pool_arn" {
  description = "Cognito User Pool ARN"
  value       = aws_cognito_user_pool.this.arn
}

output "user_pool_client_id" {
  description = "Cognito User Pool Client ID"
  value       = aws_cognito_user_pool_client.this.id
}

output "hosted_ui_domain" {
  description = "Cognito Hosted UI domain"
  value       = var.domain_prefix == "" ? null : aws_cognito_user_pool_domain.this[0].domain
}

output "oidc_provider_name" {
  description = "Configured external OIDC provider name"
  value       = var.oidc_provider_name == "" ? null : var.oidc_provider_name
}
