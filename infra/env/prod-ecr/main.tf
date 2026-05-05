module "ecr_web" {
  source                              = "../../modules/ecr"
  service_name                        = local.service_name
  env                                 = local.env
  role                                = "web"
  image_tag_mutability                = "IMMUTABLE"
  image_scanning_scan_on_push_enabled = true
}

module "ecr_python" {
  source                              = "../../modules/ecr"
  service_name                        = local.service_name
  env                                 = local.env
  role                                = "python"
  image_tag_mutability                = "IMMUTABLE"
  image_scanning_scan_on_push_enabled = true
}

module "ecr_destination_recommender" {
  source                              = "../../modules/ecr"
  service_name                        = local.service_name
  env                                 = local.env
  role                                = "destination-recommender"
  image_tag_mutability                = "IMMUTABLE"
  image_scanning_scan_on_push_enabled = true
}

module "ecr_topic_generator" {
  source                              = "../../modules/ecr"
  service_name                        = local.service_name
  env                                 = local.env
  role                                = "topic-generator"
  image_tag_mutability                = "IMMUTABLE"
  image_scanning_scan_on_push_enabled = true
}

module "ecr_go" {
  source                              = "../../modules/ecr"
  service_name                        = local.service_name
  env                                 = local.env
  role                                = "go"
  image_tag_mutability                = "IMMUTABLE"
  image_scanning_scan_on_push_enabled = true
}

# IAM Policy for ECS Deployment
data "aws_iam_policy_document" "ecs_deploy_policy" {
  statement {
    sid = "RegisterTaskDefinition"
    actions = [
      "ecs:RegisterTaskDefinition",
      "ecs:DescribeTaskDefinition",
      "ecs:DeregisterTaskDefinition"
    ]
    resources = ["*"]
  }

  statement {
    sid = "EcsServiceOperations"
    actions = [
      "ecs:RunTask",
      "ecs:DescribeTasks",
      "ecs:UpdateService",
      "ecs:DescribeServices"
    ]
    resources = ["*"]
  }

  statement {
    sid = "DescribeAuroraSecret"
    actions = [
      "secretsmanager:DescribeSecret"
    ]
    resources = [
      "arn:aws:secretsmanager:ap-northeast-1:*:secret:${local.service_name}-${local.env}-aurora-master-password-*",
      "arn:aws:secretsmanager:ap-northeast-1:*:secret:${local.service_name}-${local.env}-anthropic-api-key-*",
      "arn:aws:secretsmanager:ap-northeast-1:*:secret:${local.service_name}-${local.env}-google-maps-api-key-*"
    ]
  }

  statement {
    sid = "DescribeMatchmakingCache"
    actions = [
      "elasticache:DescribeReplicationGroups"
    ]
    resources = [
      "arn:aws:elasticache:ap-northeast-1:*:replicationgroup:${local.service_name}-${local.env}-valkey"
    ]
  }

  statement {
    sid = "PassRole"
    actions = [
      "iam:PassRole"
    ]
    resources = [
      "arn:aws:iam::*:role/${local.service_name}-${local.env}-*"
    ]
    condition {
      test     = "StringLike"
      variable = "iam:PassedToService"
      values   = ["ecs-tasks.amazonaws.com"]
    }
  }
}

module "github_actions_role" {
  source                   = "../../modules/iam/role/oidc/github"
  service_name             = local.service_name
  env                      = local.env
  github_organization_name = var.github_organization_name
  github_repository_name   = var.github_repository_name
  github_oidc_subject_patterns = [
    "repo:${var.github_organization_name}/${var.github_repository_name}:environment:production"
  ]
  inline_policy_documents = {
    "ImagePushWeb"                    = module.ecr_web.image_push_policy_document
    "ImagePushPython"                 = module.ecr_python.image_push_policy_document
    "ImagePushDestinationRecommender" = module.ecr_destination_recommender.image_push_policy_document
    "ImagePushTopicGenerator"         = module.ecr_topic_generator.image_push_policy_document
    "ImagePushGo"                     = module.ecr_go.image_push_policy_document
    "EcsDeploy"                       = data.aws_iam_policy_document.ecs_deploy_policy.json
  }
}
