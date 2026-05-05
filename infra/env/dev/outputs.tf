# output "github_actions_role_arn" {
#   description = "GitHub Secrets に設定する IAM ロールの ARN"
#   value       = module.github_actions_role.iam_role_arn
# }

output "ecs_cluster_name" {
  description = "ECS Cluster Name"
  value       = module.ecs_cluster.cluster_name
}

output "alb_dns_name" {
  description = "ALB DNS Name"
  value       = module.alb.alb_fqdn
}

output "alb_https_certificate_arn" {
  description = "ALB HTTPS Listener で利用する ACM 証明書 ARN"
  value       = local.alb_https_certificate_arn
}

output "frontdoor_domain_name" {
  description = "統一フロントドアのカスタムドメイン"
  value       = module.frontdoor.frontdoor_fqdn
}

output "frontdoor_cloudfront_domain_name" {
  description = "統一 CloudFront の domain name"
  value       = module.frontdoor.cloudfront_domain_name
}

output "frontdoor_cloudfront_distribution_id" {
  description = "統一 CloudFront distribution id"
  value       = module.frontdoor.cloudfront_distribution_id
}

output "frontdoor_waf_web_acl_arn" {
  description = "統一 CloudFront 用 WAF Web ACL ARN"
  value       = module.frontdoor.waf_web_acl_arn
}

output "api_base_url" {
  description = "API のベース URL"
  value       = "https://${module.frontdoor.frontdoor_fqdn}"
}

output "loadtest_api_internal_url" {
  description = "負荷試験用 Go API internal ALB のベース URL。loadtest_generator_security_group を付けた EC2 からのみ利用する"
  value       = "http://${module.loadtest_alb.alb_fqdn}"
}

output "loadtest_generator_security_group_id" {
  description = "負荷試験用 EC2 に付与する Security Group ID"
  value       = module.loadtest_generator_security_group.security_group_id
}

output "loadtest_generator_instance_id" {
  description = "負荷試験用 load generator EC2 instance ID"
  value       = var.enable_loadtest_generator_ec2 ? module.loadtest_generator[0].instance_id : null
}

output "loadtest_generator_private_ip" {
  description = "負荷試験用 load generator EC2 private IP"
  value       = var.enable_loadtest_generator_ec2 ? module.loadtest_generator[0].private_ip : null
}

output "loadtest_generator_ssm_start_session_command" {
  description = "負荷試験用 load generator EC2 に SSM Session Manager で接続するコマンド"
  value       = var.enable_loadtest_generator_ec2 ? "aws ssm start-session --target ${module.loadtest_generator[0].instance_id} --region ap-northeast-1" : null
}

output "image_base_url" {
  description = "画像配信のベース URL"
  value       = "https://${module.frontdoor.frontdoor_fqdn}${trimsuffix(module.frontdoor.image_path_prefix, "/")}"
}

output "image_bucket_name" {
  description = "画像格納用 S3 バケット名"
  value       = module.frontdoor.bucket_name
}

output "aurora_cluster_endpoint" {
  description = "Aurora PostgreSQL writer endpoint"
  value       = module.aurora.cluster_endpoint
}

output "aurora_cluster_port" {
  description = "Aurora PostgreSQL port"
  value       = module.aurora.port
}

output "aurora_master_password_secret_name" {
  description = "Aurora PostgreSQL master credentials secret name"
  value       = module.aurora.master_password_secret_name
}

output "matchmaking_cache_addr" {
  description = "Matchmaking status cache Valkey address"
  value       = module.matchmaking_cache.addr
}

output "matchmaking_cache_security_group_id" {
  description = "Matchmaking status cache Valkey security group ID"
  value       = module.matchmaking_cache.security_group_id
}

output "bastion_public_ip" {
  description = "Aurora 接続用 Bastion の public IP"
  value       = var.enable_aurora_bastion ? module.aurora_bastion[0].public_ip : null
}

output "bastion_public_dns" {
  description = "Aurora 接続用 Bastion の public DNS"
  value       = var.enable_aurora_bastion ? module.aurora_bastion[0].public_dns : null
}

output "bastion_ssh_user" {
  description = "Aurora 接続用 Bastion の SSH user"
  value       = var.enable_aurora_bastion ? "ec2-user" : null
}

output "cognito_user_pool_id" {
  description = "Cognito User Pool ID"
  value       = module.cognito.user_pool_id
}

output "cognito_user_pool_arn" {
  description = "Cognito User Pool ARN"
  value       = module.cognito.user_pool_arn
}

output "cognito_user_pool_client_id" {
  description = "Cognito User Pool Client ID"
  value       = module.cognito.user_pool_client_id
}

output "cognito_hosted_ui_domain" {
  description = "Cognito Hosted UI domain"
  value       = module.cognito.hosted_ui_domain
}

output "cognito_oidc_provider_name" {
  description = "Configured external OIDC provider name"
  value       = module.cognito.oidc_provider_name
}

output "cognito_oidc_credentials_secret_name" {
  description = "Perman OIDC credentials secret name"
  value       = aws_secretsmanager_secret.cognito_oidc_credentials.name
}

output "cognito_oidc_credentials_secret_arn" {
  description = "Perman OIDC credentials secret ARN"
  value       = aws_secretsmanager_secret.cognito_oidc_credentials.arn
}
