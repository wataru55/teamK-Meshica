# IAM Roles for ECS
module "roles" {
  source       = "../../modules/ecs/iam/roles"
  service_name = local.service_name
  env          = local.env
}

# ECS Cluster
module "ecs_cluster" {
  source       = "../../modules/ecs/cluster"
  service_name = local.service_name
  env          = local.env
}

# ECS Task Definition
module "ecs_task" {
  source               = "../../modules/ecs/task"
  service_name         = local.service_name
  container_definition = local.ecs_smoke_container_definition
  env                  = local.env
  task_role_arn        = module.roles.task_role_arn
  task_exec_role_arn   = module.roles.task_exec_role_arn
}

# ECR Repository
module "ecr_web" {
  source       = "../../modules/ecr"
  service_name = local.service_name
  env          = local.env
  role         = "web"
}

locals {
  ecs_smoke_container_definition = jsonencode([
    {
      name      = "http-echo"
      image     = "hashicorp/http-echo:1.0.0"
      cpu       = 256
      memory    = 512
      essential = true
      command = [
        "-listen",
        ":8080",
        "-text",
        "ok"
      ]
      portMappings = [
        {
          containerPort = 8080
          hostPort      = 8080
        }
      ]
    }
  ])
}

resource "random_password" "api_origin_verify_header_value" {
  length  = 32
  special = false
}

data "aws_ec2_managed_prefix_list" "cloudfront_origin_facing" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

# Security Group for ALB
module "alb_security_group" {
  source         = "../../modules/security_group"
  service_name   = local.service_name
  service_suffix = "alb"
  env            = local.env
  vpc_id         = local.vpc_id

  security_group_ingress_ports           = [443]
  security_group_ingress_prefix_list_ids = [data.aws_ec2_managed_prefix_list.cloudfront_origin_facing.id]
  security_group_egress_cidrs            = ["0.0.0.0/0"]
}

# Security Group for ECS
module "ecs_security_group" {
  source         = "../../modules/security_group"
  service_name   = local.service_name
  service_suffix = "ecs"
  env            = local.env
  vpc_id         = local.vpc_id

  security_group_ingress_ports = [8080]
  security_group_ingress_sgs   = [module.alb_security_group.security_group_id]
  security_group_egress_cidrs  = ["0.0.0.0/0"]
}

# ALB
module "alb" {
  source       = "../../modules/ecs/service/alb"
  service_name = local.service_name
  env          = local.env

  alb_subnet_ids                     = local.public_subnet_ids
  alb_security_group_ids             = [module.alb_security_group.security_group_id]
  alb_enable_redirect_http_to_https  = local.alb_https_enabled
  alb_enable_https_listener          = local.alb_https_enabled
  alb_enable_origin_verification     = true
  alb_https_certificate_arn          = local.alb_https_certificate_arn
  alb_origin_verify_header_name      = local.api_origin_verify_header_name
  alb_origin_verify_header_value     = random_password.api_origin_verify_header_value.result
  alb_target_group_port              = 8080
  alb_target_group_health_check_port = 8080
  alb_vpc_id                         = local.vpc_id
}

module "frontdoor" {
  source = "../../modules/frontdoor"
  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  service_name                   = local.service_name
  env                            = local.env
  route53_zone_name              = var.route53_zone_name
  record_name                    = var.frontdoor_record_name
  api_origin_domain_name         = var.alb_domain_name
  api_origin_protocol_policy     = var.api_origin_protocol_policy
  api_origin_custom_header_name  = local.api_origin_verify_header_name
  api_origin_custom_header_value = random_password.api_origin_verify_header_value.result
  price_class                    = var.cloudfront_price_class
  bucket_force_destroy           = var.image_bucket_force_destroy
  waf_rate_limit                 = var.waf_rate_limit
  waf_enable_bot_control         = var.waf_enable_bot_control
}

# ECS Service
module "ecs_service" {
  source       = "../../modules/ecs/service"
  service_name = local.service_name
  env          = local.env

  ecs_service_cluster_arn                     = data.aws_ecs_cluster.cluster.arn
  ecs_service_subnets                         = local.private_subnet_ids
  ecs_service_security_groups                 = [module.ecs_security_group.security_group_id]
  ecs_service_task_definition_arn             = data.aws_ecs_task_definition.task_definition.arn_without_revision
  ecs_service_alb_target_group_arn            = module.alb.alb_target_group_arn
  ecs_service_alb_target_group_container_name = "http-echo"
  ecs_service_alb_target_group_container_port = 8080
  ecs_service_additional_tags                 = {}
}

# # GitHub OIDC Provider
# module "github_oidc_provider" {
#   source = "../../modules/iam/provider/oidc/github"
# }

# # GitHub Actions IAM Role
# module "github_actions_role" {
#   source                   = "../../modules/iam/role/oidc/github"
#   service_name             = local.service_name
#   env                      = local.env
#   github_organization_name = "" #TODO: kteamのorgにする
#   github_repository_name   = "" #TODO: kteamのrepoにする
#   inline_policy_documents = {
#     "ImagePush" = module.ecr_web.image_push_policy_document
#   }

#   depends_on = [module.github_oidc_provider]
# }

# Aurora Serverless v2
# module "aurora" {
#   source = "../../modules/rds/aurora"

#   service_name = local.service_name
#   env          = local.env

#   # Network
#   vpc_id     = local.vpc_id
#   subnet_ids = local.private_db_subnet_ids

#   # Engine (Aurora MySQL)
#   engine         = "aurora-mysql"
#   engine_version = "8.0.mysql_aurora.3.05.2"

#   # Database
#   database_name   = "app"
#   master_username = "admin"

#   # Serverless v2 (dev: minimal cost)
#   serverless_min_capacity = 0.5
#   serverless_max_capacity = 1
#   instance_count          = 1

#   # Security - Allow access from ECS
#   allowed_security_group_ids = [module.ecs_security_group.security_group_id]

#   # Backup (dev: minimal)
#   backup_retention_period = 1

#   # Deletion settings (dev: allow easy cleanup)
#   skip_final_snapshot = true
#   deletion_protection = false

#   # Performance Insights (dev: disabled for cost)
#   performance_insights_enabled = false
# }
