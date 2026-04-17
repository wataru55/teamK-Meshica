output "ecr_repository_arn" {
  description = "ECR Repository ARN"
  value       = module.ecr_web.repository_arn
}

output "ecr_repository_url" {
  description = "ECR Repository URL"
  value       = module.ecr_web.repository_url
}

output "github_actions_role_arn" {
  description = "GitHub Actions から Assume する IAM ロールの ARN"
  value       = module.github_actions_role.iam_role_arn
}
