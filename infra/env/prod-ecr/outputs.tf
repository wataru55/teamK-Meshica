output "ecr_repository_arn" {
  description = "ECR Repository ARN"
  value       = module.ecr_web.repository_arn
}

output "ecr_repository_url" {
  description = "ECR Repository URL"
  value       = module.ecr_web.repository_url
}

output "ecr_python_repository_arn" {
  description = "Python ECR Repository ARN"
  value       = module.ecr_python.repository_arn
}

output "ecr_python_repository_url" {
  description = "Python ECR Repository URL"
  value       = module.ecr_python.repository_url
}

output "ecr_destination_recommender_repository_arn" {
  description = "Destination recommender ECR Repository ARN"
  value       = module.ecr_destination_recommender.repository_arn
}

output "ecr_destination_recommender_repository_url" {
  description = "Destination recommender ECR Repository URL"
  value       = module.ecr_destination_recommender.repository_url
}

output "ecr_topic_generator_repository_arn" {
  description = "Topic generator ECR Repository ARN"
  value       = module.ecr_topic_generator.repository_arn
}

output "ecr_topic_generator_repository_url" {
  description = "Topic generator ECR Repository URL"
  value       = module.ecr_topic_generator.repository_url
}

output "ecr_go_repository_arn" {
  description = "Go ECR Repository ARN"
  value       = module.ecr_go.repository_arn
}

output "ecr_go_repository_url" {
  description = "Go ECR Repository URL"
  value       = module.ecr_go.repository_url
}

output "github_actions_role_arn" {
  description = "GitHub Actions から Assume する IAM ロールの ARN"
  value       = module.github_actions_role.iam_role_arn
}
