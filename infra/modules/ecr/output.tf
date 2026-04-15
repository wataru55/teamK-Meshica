output "repository_arn" {
  description = "ECRリポジトリのARN"
  value       = aws_ecr_repository.repository.arn
}

output "repository_url" {
  description = "ECRリポジトリのURL"
  value       = aws_ecr_repository.repository.repository_url
}

output "image_push_policy_document" {
  description = "コンテナイメージプッシュに必要なIAMポリシードキュメント"
  value       = data.aws_iam_policy_document.image_push_policy_document.json
}
