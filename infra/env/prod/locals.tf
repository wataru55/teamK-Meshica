locals {
  service_name                  = "meshica"
  env                           = "prod"
  api_origin_verify_header_name = "X-Origin-Verify"

  # Commonから取得するVPC情報
  vpc_id                = data.terraform_remote_state.common.outputs.vpc_id
  public_subnet_ids     = data.terraform_remote_state.common.outputs.public_subnet_ids
  private_subnet_ids    = data.terraform_remote_state.common.outputs.private_subnet_ids
  private_db_subnet_ids = data.terraform_remote_state.common.outputs.private_db_subnet_ids

  alb_https_certificate_arn = var.existing_alb_certificate_arn != "" ? var.existing_alb_certificate_arn : try(aws_acm_certificate_validation.alb[0].certificate_arn, "")
  alb_https_enabled         = var.manage_alb_certificate || var.existing_alb_certificate_arn != ""
  api_origin_domain_name    = var.alb_domain_name != "" ? var.alb_domain_name : module.alb.alb_fqdn
  oidc_credentials = var.cognito_oidc_credentials_enabled ? try(
    jsondecode(nonsensitive(data.aws_secretsmanager_secret_version.cognito_oidc_credentials[0].secret_string)),
    {}
  ) : {}
}
