# IAM Roles for ECS
data "aws_iam_policy_document" "task_exec_role_secret_access" {
  statement {
    sid = "ReadAuroraMasterSecret"
    actions = [
      "secretsmanager:GetSecretValue"
    ]
    resources = [
      module.aurora.master_password_secret_arn,
      aws_secretsmanager_secret.anthropic_api_key.arn,
      aws_secretsmanager_secret.google_maps_api_key.arn
    ]
  }
}

data "aws_iam_policy_document" "task_role_adot_telemetry_write" {
  statement {
    sid = "WriteADOTTelemetry"
    actions = [
      "xray:PutTraceSegments",
      "xray:PutTelemetryRecords",
      "xray:GetSamplingRules",
      "xray:GetSamplingTargets",
      "xray:GetSamplingStatisticSummaries",
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams",
      "logs:PutLogEvents",
      "cloudwatch:PutMetricData"
    ]
    resources = ["*"]
  }
}

data "aws_iam_policy_document" "task_role_avatar_object_access" {
  statement {
    sid = "AvatarObjectAccess"
    actions = [
      "s3:PutObject",
      "s3:GetObject"
    ]
    resources = [
      "${module.frontdoor.bucket_arn}/users/*/avatars/*"
    ]
  }
}

module "roles" {
  source       = "../../modules/ecs/iam/roles"
  service_name = local.service_name
  env          = local.env
  task_exec_role_inline_policies = {
    ReadAuroraMasterSecret = data.aws_iam_policy_document.task_exec_role_secret_access.json
  }
  task_role_inline_policies = {
    ADOTTelemetryWrite = data.aws_iam_policy_document.task_role_adot_telemetry_write.json
    AvatarObjectAccess = data.aws_iam_policy_document.task_role_avatar_object_access.json
  }
}

# ECS Cluster
module "ecs_cluster" {
  source       = "../../modules/ecs/cluster"
  service_name = local.service_name
  env          = local.env
}

# Service Connect Namespace
module "service_connect_namespace" {
  source       = "../../modules/ecs/service_connect/namespace"
  service_name = local.service_name
  env          = local.env
}


resource "aws_secretsmanager_secret" "cognito_oidc_credentials" {
  name        = var.cognito_oidc_credentials_secret_name
  description = "Perman OIDC credentials for Cognito. Secret string must be JSON with client_id and client_secret."
}

data "aws_secretsmanager_secret_version" "cognito_oidc_credentials" {
  count = var.cognito_oidc_credentials_enabled ? 1 : 0

  secret_id = aws_secretsmanager_secret.cognito_oidc_credentials.id
}

resource "aws_secretsmanager_secret" "anthropic_api_key" {
  name        = "${local.service_name}-${local.env}-anthropic-api-key"
  description = "Anthropic API key used by ML Python services."
}

resource "aws_secretsmanager_secret" "google_maps_api_key" {
  name        = "${local.service_name}-${local.env}-google-maps-api-key"
  description = "Google Maps API key used by destination-recommender."
}

module "cognito" {
  source = "../../modules/cognito"

  service_name    = local.service_name
  env             = local.env
  domain_prefix   = var.cognito_domain_prefix
  callback_urls   = var.cognito_login_callback_urls
  logout_urls     = var.cognito_logout_callback_urls
  generate_secret = var.cognito_generate_secret

  oidc_provider_name          = var.cognito_oidc_provider_name
  oidc_client_id              = try(local.oidc_credentials.client_id, "")
  oidc_client_secret          = try(local.oidc_credentials.client_secret, "")
  oidc_authorize_scopes       = var.cognito_oidc_authorize_scopes
  oidc_issuer                 = "https://federation.perman.jp"
  oidc_authorization_endpoint = "https://federation.perman.jp/api/v1/oidc/authz"
  oidc_token_endpoint         = "https://federation.perman.jp/api/v1/oidc/token"
  oidc_userinfo_endpoint      = "https://federation.perman.jp/api/v1/oidc/userinfo"
  oidc_jwks_uri               = "https://federation.perman.jp/api/v1/oidc/jwks"

  oidc_attribute_mapping = {
    email       = "email"
    family_name = "family_name"
    given_name  = "given_name"
    username    = "sub"
  }
}

# CloudWatch Logs for Go
resource "aws_cloudwatch_log_group" "go" {
  name              = "/ecs/${local.service_name}-${local.env}/go"
  retention_in_days = 7

  tags = {
    Name        = "${local.service_name}-${local.env}-go-logs"
    ServiceName = local.service_name
    Environment = local.env
  }
}

resource "aws_cloudwatch_log_group" "go_loadtest" {
  name              = "/ecs/${local.service_name}-${local.env}/go-loadtest"
  retention_in_days = 7

  tags = {
    Name        = "${local.service_name}-${local.env}-go-loadtest-logs"
    ServiceName = local.service_name
    Environment = local.env
    Purpose     = "loadtest"
  }
}

# CloudWatch Logs for Python
resource "aws_cloudwatch_log_group" "python" {
  name              = "/ecs/${local.service_name}-${local.env}/python"
  retention_in_days = 7

  tags = {
    Name        = "${local.service_name}-${local.env}-python-logs"
    ServiceName = local.service_name
    Environment = local.env
  }
}

resource "aws_cloudwatch_log_group" "match_worker" {
  name              = "/ecs/${local.service_name}-${local.env}/match-worker"
  retention_in_days = 7

  tags = {
    Name        = "${local.service_name}-${local.env}-match-worker-logs"
    ServiceName = local.service_name
    Environment = local.env
  }
}

# Go Task Definition
module "ecs_task_go" {
  source                 = "../../modules/ecs/task"
  service_name           = "${local.service_name}-go"
  container_definition   = local.go_container_definition
  env                    = local.env
  task_role_arn          = module.roles.task_role_arn
  task_exec_role_arn     = module.roles.task_exec_role_arn
  task_cpu_allocation    = 1024
  task_memory_allocation = 2048
}

module "ecs_task_go_loadtest" {
  source                 = "../../modules/ecs/task"
  service_name           = "${local.service_name}-go-loadtest"
  container_definition   = local.go_loadtest_container_definition
  env                    = local.env
  task_role_arn          = module.roles.task_role_arn
  task_exec_role_arn     = module.roles.task_exec_role_arn
  task_cpu_allocation    = 1024
  task_memory_allocation = 2048
  task_additional_tags = {
    Purpose = "loadtest"
  }
}

# Python Task Definition
module "ecs_task_python" {
  source                 = "../../modules/ecs/task"
  service_name           = "${local.service_name}-python"
  container_definition   = local.python_container_definition
  env                    = local.env
  task_role_arn          = module.roles.task_role_arn
  task_exec_role_arn     = module.roles.task_exec_role_arn
  task_cpu_allocation    = 2048
  task_memory_allocation = 4096
}

module "ecs_task_match_worker" {
  source                 = "../../modules/ecs/task"
  service_name           = "${local.service_name}-match-worker"
  env                    = local.env
  task_role_arn          = module.roles.task_role_arn
  task_exec_role_arn     = module.roles.task_exec_role_arn
  task_cpu_allocation    = 512
  task_memory_allocation = 1024
  container_definition = jsonencode([
    {
      name      = "match-worker"
      image     = "${local.ecr_go_repository_url}:latest"
      cpu       = 256
      memory    = 512
      essential = true
      command   = ["/bin/match-worker"]
      environment = [
        {
          name  = "DB_SSLMODE"
          value = "require"
        },
        {
          name  = "MATCH_WORKER_INTERVAL"
          value = "5s"
        },
        {
          name  = "MATCH_MIN_PARTY_SIZE"
          value = "3"
        },
        {
          name  = "MATCHMAKING_ML_ENDPOINT"
          value = "python:50051"
        },
        {
          name  = "MATCHMAKING_BATCH_LOCK_ID"
          value = "260421"
        },
        {
          name  = "MATCHMAKING_CACHE_PROVIDER"
          value = "redis"
        },
        {
          name  = "MATCHMAKING_CACHE_ADDR"
          value = module.matchmaking_cache.addr
        },
        {
          name  = "MATCHMAKING_CACHE_TLS"
          value = "true"
        },
        {
          name  = "MATCHMAKING_CACHE_KEY_PREFIX"
          value = "meshica-dev"
        },
        {
          name  = "MATCHMAKING_CACHE_TTL_STATUS"
          value = "45s"
        },
        {
          name  = "MATCHMAKING_CACHE_TTL_PARTY"
          value = "15m"
        }
      ]
      secrets = [
        {
          name      = "DB_HOST"
          valueFrom = "${module.aurora.master_password_secret_arn}:host::"
        },
        {
          name      = "DB_PORT"
          valueFrom = "${module.aurora.master_password_secret_arn}:port::"
        },
        {
          name      = "DB_NAME"
          valueFrom = "${module.aurora.master_password_secret_arn}:dbname::"
        },
        {
          name      = "DB_USER"
          valueFrom = "${module.aurora.master_password_secret_arn}:username::"
        },
        {
          name      = "DB_PASSWORD"
          valueFrom = "${module.aurora.master_password_secret_arn}:password::"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/${local.service_name}-${local.env}/match-worker"
          "awslogs-region"        = "ap-northeast-1"
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}

locals {
  # ECRリポジトリURL
  ecr_go_repository_url                      = data.terraform_remote_state.dev_ecr.outputs.ecr_go_repository_url
  ecr_python_repository_url                  = data.terraform_remote_state.dev_ecr.outputs.ecr_python_repository_url
  ecr_destination_recommender_repository_url = data.terraform_remote_state.dev_ecr.outputs.ecr_destination_recommender_repository_url
  ecr_topic_generator_repository_url         = data.terraform_remote_state.dev_ecr.outputs.ecr_topic_generator_repository_url

  # Go Container Definition
  go_container_definition = jsonencode([
    {
      name      = "go-api"
      image     = "${local.ecr_go_repository_url}:latest"
      cpu       = 512
      memory    = 1024
      essential = true
      dependsOn = [
        {
          containerName = "aws-otel-collector"
          condition     = "START"
        }
      ]
      portMappings = [
        {
          name          = "http"
          containerPort = 8080
          protocol      = "tcp"
          appProtocol   = "http"
        },
        {
          name          = "grpc"
          containerPort = 50051
          protocol      = "tcp"
          appProtocol   = "grpc"
        }
      ]
      environment = [
        {
          name  = "DB_SSLMODE"
          value = "require"
        },
        {
          name  = "OTEL_EXPORTER_OTLP_ENDPOINT"
          value = "localhost:4317"
        },
        {
          name  = "OTEL_SERVICE_NAME"
          value = "${local.service_name}-go-${local.env}"
        },
        {
          name  = "AUTH_API_AUTH_PROVIDER"
          value = var.auth_api_auth_provider
        },
        {
          name  = "AWS_REGION"
          value = "ap-northeast-1"
        },
        {
          name  = "AVATAR_UPLOAD_BUCKET"
          value = module.frontdoor.bucket_name
        },
        {
          name  = "AVATAR_URL_BASE"
          value = "https://${module.frontdoor.frontdoor_fqdn}${trimsuffix(module.frontdoor.image_path_prefix, "/")}"
        },
        {
          name  = "AUTH_START_LOGIN_COGNITO_AUTHORIZATION_ENDPOINT"
          value = "https://meshica-dev.auth.ap-northeast-1.amazoncognito.com/oauth2/authorize"
        },
        {
          name  = "AUTH_START_LOGIN_COGNITO_CLIENT_ID"
          value = "3db93ap6g3vlrplqb4opd60h9p"
        },
        {
          name  = "AUTH_SYNC_IDENTITY_COGNITO_USER_POOL_ID"
          value = "ap-northeast-1_Kve5rL6Xm"
        },
        {
          name  = "AUTH_START_LOGIN_COGNITO_SCOPE"
          value = "openid email profile"
        },
        {
          name  = "AUTH_START_LOGIN_COGNITO_IDENTITY_PROVIDER"
          value = "Perman"
        },
        {
          name  = "AUTH_START_LOGIN_CALLBACK_URL_MOBILE"
          value = "meshica-dev://auth/callback"
        },
        {
          name  = "DESTINATION_RECOMMENDER_PROVIDER"
          value = "grpc"
        },
        {
          name  = "DESTINATION_RECOMMENDER_ENDPOINT"
          value = "destination-recommender:50052"
        },
        {
          name  = "MATCHMAKING_CACHE_PROVIDER"
          value = "redis"
        },
        {
          name  = "MATCHMAKING_CACHE_ADDR"
          value = module.matchmaking_cache.addr
        },
        {
          name  = "MATCHMAKING_CACHE_TLS"
          value = "true"
        },
        {
          name  = "MATCHMAKING_CACHE_KEY_PREFIX"
          value = "meshica-dev"
        },
        {
          name  = "MATCHMAKING_CACHE_TTL_STATUS"
          value = "45s"
        },
        {
          name  = "MATCHMAKING_CACHE_TTL_PARTY"
          value = "15m"
        }
      ]
      secrets = [
        {
          name      = "DB_HOST"
          valueFrom = "${module.aurora.master_password_secret_arn}:host::"
        },
        {
          name      = "DB_PORT"
          valueFrom = "${module.aurora.master_password_secret_arn}:port::"
        },
        {
          name      = "DB_NAME"
          valueFrom = "${module.aurora.master_password_secret_arn}:dbname::"
        },
        {
          name      = "DB_USER"
          valueFrom = "${module.aurora.master_password_secret_arn}:username::"
        },
        {
          name      = "DB_PASSWORD"
          valueFrom = "${module.aurora.master_password_secret_arn}:password::"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/${local.service_name}-${local.env}/go"
          "awslogs-region"        = "ap-northeast-1"
          "awslogs-stream-prefix" = "ecs"
        }
      }
    },
    {
      name      = "aws-otel-collector"
      image     = "public.ecr.aws/aws-observability/aws-otel-collector:latest"
      cpu       = 128
      memory    = 256
      essential = true
      command   = ["--config=/etc/ecs/ecs-default-config.yaml"]
      portMappings = [
        {
          name          = "otlp-grpc"
          containerPort = 4317
          protocol      = "tcp"
          appProtocol   = "grpc"
        },
        {
          name          = "otlp-http"
          containerPort = 4318
          protocol      = "tcp"
          appProtocol   = "http"
        }
      ]
      environment = [
        {
          name  = "AWS_REGION"
          value = "ap-northeast-1"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/${local.service_name}-${local.env}/go"
          "awslogs-region"        = "ap-northeast-1"
          "awslogs-stream-prefix" = "adot"
        }
      }
    }
  ])

  go_loadtest_container_definition = jsonencode([
    for container in jsondecode(local.go_container_definition) : merge(
      container,
      {
        logConfiguration = merge(container.logConfiguration, {
          options = merge(container.logConfiguration.options, {
            "awslogs-group" = "/ecs/${local.service_name}-${local.env}/go-loadtest"
          })
        })
      },
      container.name == "go-api" ? {
        environment = [
          for env_var in container.environment :
          env_var.name == "AUTH_API_AUTH_PROVIDER" ? {
            name  = env_var.name
            value = "stub"
            } : env_var.name == "OTEL_SERVICE_NAME" ? {
            name  = env_var.name
            value = "${local.service_name}-go-loadtest-${local.env}"
          } : env_var
        ]
      } : {}
    )
  ])

  # Python Container Definition
  python_container_definition = jsonencode([
    {
      name      = "python-ml"
      image     = "${local.ecr_python_repository_url}:latest"
      cpu       = 256
      memory    = 512
      essential = true
      portMappings = [
        {
          name          = "grpc"
          containerPort = 50051
          protocol      = "tcp"
          appProtocol   = "grpc"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/${local.service_name}-${local.env}/python"
          "awslogs-region"        = "ap-northeast-1"
          "awslogs-stream-prefix" = "match-maker"
        }
      }
    },
    {
      name      = "destination-recommender"
      image     = "${local.ecr_destination_recommender_repository_url}:latest"
      cpu       = 512
      memory    = 1536
      essential = true
      command   = ["-m", "destination_recommender.cmd.main", "--port", "50052"]
      portMappings = [
        {
          name          = "destination-grpc"
          containerPort = 50052
          protocol      = "tcp"
          appProtocol   = "grpc"
        }
      ]
      environment = [
        {
          name  = "DB_SSLMODE"
          value = "require"
        },
        {
          name  = "USER_REPOSITORY_PROVIDER"
          value = "sqlalchemy"
        },
        {
          name  = "LLM_PROVIDER"
          value = "anthropic"
        },
        {
          name  = "SEARCH_NEARBY_PROVIDER"
          value = "google"
        }
      ]
      secrets = [
        {
          name      = "DB_HOST"
          valueFrom = "${module.aurora.master_password_secret_arn}:host::"
        },
        {
          name      = "DB_PORT"
          valueFrom = "${module.aurora.master_password_secret_arn}:port::"
        },
        {
          name      = "DB_NAME"
          valueFrom = "${module.aurora.master_password_secret_arn}:dbname::"
        },
        {
          name      = "DB_USER"
          valueFrom = "${module.aurora.master_password_secret_arn}:username::"
        },
        {
          name      = "DB_PASSWORD"
          valueFrom = "${module.aurora.master_password_secret_arn}:password::"
        },
        {
          name      = "ANTHROPIC_API_KEY"
          valueFrom = aws_secretsmanager_secret.anthropic_api_key.arn
        },
        {
          name      = "GOOGLE_MAPS_API_KEY"
          valueFrom = aws_secretsmanager_secret.google_maps_api_key.arn
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/${local.service_name}-${local.env}/python"
          "awslogs-region"        = "ap-northeast-1"
          "awslogs-stream-prefix" = "destination-recommender"
        }
      }
    },
    {
      name      = "topic-generator"
      image     = "${local.ecr_topic_generator_repository_url}:latest"
      cpu       = 512
      memory    = 1536
      essential = true
      portMappings = [
        {
          name          = "topic-grpc"
          containerPort = 50053
          protocol      = "tcp"
          appProtocol   = "grpc"
        }
      ]
      environment = [
        {
          name  = "DB_SSLMODE"
          value = "require"
        },
        {
          name  = "USER_REPOSITORY_PROVIDER"
          value = "sqlalchemy"
        },
        {
          name  = "GRPC_PORT"
          value = "50053"
        },
        {
          name  = "LLM_PROVIDER"
          value = "anthropic"
        }
      ]
      secrets = [
        {
          name      = "DB_HOST"
          valueFrom = "${module.aurora.master_password_secret_arn}:host::"
        },
        {
          name      = "DB_PORT"
          valueFrom = "${module.aurora.master_password_secret_arn}:port::"
        },
        {
          name      = "DB_NAME"
          valueFrom = "${module.aurora.master_password_secret_arn}:dbname::"
        },
        {
          name      = "DB_USER"
          valueFrom = "${module.aurora.master_password_secret_arn}:username::"
        },
        {
          name      = "DB_PASSWORD"
          valueFrom = "${module.aurora.master_password_secret_arn}:password::"
        },
        {
          name      = "ANTHROPIC_API_KEY"
          valueFrom = aws_secretsmanager_secret.anthropic_api_key.arn
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/${local.service_name}-${local.env}/python"
          "awslogs-region"        = "ap-northeast-1"
          "awslogs-stream-prefix" = "topic-generator"
        }
      }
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

# Security Group for Go ECS
module "ecs_go_security_group" {
  source         = "../../modules/security_group"
  service_name   = local.service_name
  service_suffix = "ecs-go"
  env            = local.env
  vpc_id         = local.vpc_id

  security_group_ingress_ports = [8080]
  security_group_ingress_sgs   = [module.alb_security_group.security_group_id]
  security_group_egress_cidrs  = ["0.0.0.0/0"]
}

module "loadtest_generator_security_group" {
  source         = "../../modules/security_group"
  service_name   = local.service_name
  service_suffix = "loadtest-generator"
  env            = local.env
  vpc_id         = local.vpc_id

  security_group_ingress_ports = []
  security_group_egress_cidrs  = ["0.0.0.0/0"]
  security_group_additional_tags = {
    Purpose = "loadtest"
  }
}

module "loadtest_alb_security_group" {
  source         = "../../modules/security_group"
  service_name   = local.service_name
  service_suffix = "loadtest-alb"
  env            = local.env
  vpc_id         = local.vpc_id

  security_group_ingress_ports = [80]
  security_group_ingress_sgs   = [module.loadtest_generator_security_group.security_group_id]
  security_group_egress_cidrs  = ["0.0.0.0/0"]
  security_group_additional_tags = {
    Purpose = "loadtest"
  }
}

module "ecs_go_loadtest_security_group" {
  source         = "../../modules/security_group"
  service_name   = local.service_name
  service_suffix = "ecs-go-loadtest"
  env            = local.env
  vpc_id         = local.vpc_id

  security_group_ingress_ports = [8080]
  security_group_ingress_sgs   = [module.loadtest_alb_security_group.security_group_id]
  security_group_egress_cidrs  = ["0.0.0.0/0"]
  security_group_additional_tags = {
    Purpose = "loadtest"
  }
}

# Security Group for Python ECS
module "ecs_python_security_group" {
  source         = "../../modules/security_group"
  service_name   = local.service_name
  service_suffix = "ecs-python"
  env            = local.env
  vpc_id         = local.vpc_id

  security_group_ingress_ports = [50051, 50052, 50053]
  security_group_ingress_sgs = [
    module.ecs_go_security_group.security_group_id,
    module.ecs_match_worker_security_group.security_group_id
  ]
  security_group_egress_cidrs = ["0.0.0.0/0"]
}

resource "aws_security_group_rule" "python_ingress_from_go_loadtest" {
  for_each = toset(["50051", "50052", "50053"])

  type                     = "ingress"
  security_group_id        = module.ecs_python_security_group.security_group_id
  source_security_group_id = module.ecs_go_loadtest_security_group.security_group_id
  protocol                 = "tcp"
  from_port                = tonumber(each.value)
  to_port                  = tonumber(each.value)
  description              = "Allow load-test Go API to call Python services"
}

module "ecs_match_worker_security_group" {
  source         = "../../modules/security_group"
  service_name   = local.service_name
  service_suffix = "ecs-match-worker"
  env            = local.env
  vpc_id         = local.vpc_id

  security_group_ingress_ports = []
  security_group_egress_cidrs  = ["0.0.0.0/0"]
}

module "matchmaking_cache" {
  source       = "../../modules/elasticache/valkey"
  service_name = local.service_name
  env          = local.env
  vpc_id       = local.vpc_id
  subnet_ids   = local.private_subnet_ids

  node_type          = "cache.t4g.small"
  num_cache_clusters = 1

  allowed_security_group_ids = [
    module.ecs_go_security_group.security_group_id,
    module.ecs_go_loadtest_security_group.security_group_id,
    module.ecs_match_worker_security_group.security_group_id
  ]

  additional_tags = {
    Name    = "${local.service_name}-${local.env}-matchmaking-cache"
    Purpose = "matchmaking-status-cache"
  }
}

module "aurora_bastion_security_group" {
  count = var.enable_aurora_bastion ? 1 : 0

  source         = "../../modules/security_group"
  service_name   = local.service_name
  service_suffix = "aurora-bastion"
  env            = local.env
  vpc_id         = local.vpc_id

  security_group_ingress_ports = [22]
  security_group_ingress_cidrs = var.bastion_allowed_ssh_cidrs
  security_group_egress_cidrs  = ["0.0.0.0/0"]
}

module "aurora_bastion" {
  count = var.enable_aurora_bastion ? 1 : 0

  source = "../../modules/bastion"

  service_name       = local.service_name
  env                = local.env
  subnet_id          = local.public_subnet_ids[0]
  security_group_ids = [module.aurora_bastion_security_group[0].security_group_id]
  instance_type      = var.bastion_instance_type
  key_name           = var.bastion_key_name
}

module "loadtest_generator" {
  count = var.enable_loadtest_generator_ec2 ? 1 : 0

  source = "../../modules/load_generator"

  service_name         = local.service_name
  env                  = local.env
  subnet_id            = local.private_subnet_ids[0]
  security_group_ids   = [module.loadtest_generator_security_group.security_group_id]
  instance_type        = var.loadtest_generator_instance_type
  key_name             = var.loadtest_generator_key_name
  root_volume_size     = var.loadtest_generator_root_volume_size
  artifact_bucket_name = var.loadtest_artifact_bucket_name
  artifact_prefix      = var.loadtest_artifact_prefix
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
  alb_target_group_health_check_path = "/health"
  alb_vpc_id                         = local.vpc_id
}

module "loadtest_alb" {
  source         = "../../modules/ecs/service/alb"
  service_name   = local.service_name
  service_suffix = "loadtest"
  env            = local.env

  alb_internal                       = true
  alb_subnet_ids                     = local.private_subnet_ids
  alb_security_group_ids             = [module.loadtest_alb_security_group.security_group_id]
  alb_enable_redirect_http_to_https  = false
  alb_enable_https_listener          = false
  alb_target_group_port              = 8080
  alb_target_group_health_check_port = 8080
  alb_target_group_health_check_path = "/health"
  alb_vpc_id                         = local.vpc_id
  alb_additional_tags = {
    Purpose = "loadtest"
  }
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

# Go ECS Service (ALB + Service Connect)
module "ecs_service_go" {
  source         = "../../modules/ecs/service"
  service_name   = local.service_name
  service_suffix = "go"
  env            = local.env

  ecs_service_cluster_arn                     = data.aws_ecs_cluster.cluster.arn
  ecs_service_subnets                         = local.private_subnet_ids
  ecs_service_security_groups                 = [module.ecs_go_security_group.security_group_id]
  ecs_service_task_definition_arn             = data.aws_ecs_task_definition.task_definition_go.arn_without_revision
  ecs_service_alb_target_group_arn            = module.alb.alb_target_group_arn
  ecs_service_alb_target_group_container_name = "go-api"
  ecs_service_alb_target_group_container_port = 8080
  ecs_service_task_desired_count              = 1

  # Service Connect設定
  ecs_service_connect_enabled   = true
  ecs_service_connect_namespace = module.service_connect_namespace.namespace_arn
  ecs_service_connect_services  = []

  ecs_service_additional_tags = {}

  depends_on = [module.ecs_task_go, aws_cloudwatch_log_group.go]
}

module "ecs_service_go_loadtest" {
  source         = "../../modules/ecs/service"
  service_name   = local.service_name
  service_suffix = "go-loadtest"
  env            = local.env

  ecs_service_cluster_arn                     = data.aws_ecs_cluster.cluster.arn
  ecs_service_subnets                         = local.private_subnet_ids
  ecs_service_security_groups                 = [module.ecs_go_loadtest_security_group.security_group_id]
  ecs_service_task_definition_arn             = data.aws_ecs_task_definition.task_definition_go_loadtest.arn_without_revision
  ecs_service_alb_target_group_arn            = module.loadtest_alb.alb_target_group_arn
  ecs_service_alb_target_group_container_name = "go-api"
  ecs_service_alb_target_group_container_port = 8080
  ecs_service_task_desired_count              = var.loadtest_go_desired_count

  ecs_service_connect_enabled   = false
  ecs_service_connect_namespace = module.service_connect_namespace.namespace_arn
  ecs_service_connect_services  = []

  ecs_service_additional_tags = {
    Purpose = "loadtest"
  }

  depends_on = [module.ecs_task_go_loadtest, aws_cloudwatch_log_group.go_loadtest]
}

# Python ECS Service (Service Connect only)
module "ecs_service_python" {
  source         = "../../modules/ecs/service"
  service_name   = local.service_name
  service_suffix = "python"
  env            = local.env

  ecs_service_cluster_arn         = data.aws_ecs_cluster.cluster.arn
  ecs_service_subnets             = local.private_subnet_ids
  ecs_service_security_groups     = [module.ecs_python_security_group.security_group_id]
  ecs_service_task_definition_arn = data.aws_ecs_task_definition.task_definition_python.arn_without_revision
  ecs_service_task_desired_count  = 1

  # Service Connect設定（PythonはService Connectで公開）
  ecs_service_connect_enabled   = true
  ecs_service_connect_namespace = module.service_connect_namespace.namespace_arn
  ecs_service_connect_services = [
    {
      port_name         = "grpc"
      discovery_name    = "python"
      client_alias_port = 50051
      client_alias_dns  = "python"
    },
    {
      port_name                   = "destination-grpc"
      discovery_name              = "destination-recommender"
      client_alias_port           = 50052
      client_alias_dns            = "destination-recommender"
      per_request_timeout_seconds = 60
    },
    {
      port_name                   = "topic-grpc"
      discovery_name              = "topic-generator"
      client_alias_port           = 50053
      client_alias_dns            = "topic-generator"
      per_request_timeout_seconds = 60
    }
  ]

  ecs_service_additional_tags = {}

  depends_on = [module.ecs_task_python, aws_cloudwatch_log_group.python]
}

module "ecs_service_match_worker" {
  source         = "../../modules/ecs/service"
  service_name   = local.service_name
  service_suffix = "match-worker"
  env            = local.env

  ecs_service_cluster_arn         = data.aws_ecs_cluster.cluster.arn
  ecs_service_subnets             = local.private_subnet_ids
  ecs_service_security_groups     = [module.ecs_match_worker_security_group.security_group_id]
  ecs_service_task_definition_arn = data.aws_ecs_task_definition.task_definition_match_worker.arn_without_revision
  ecs_service_task_desired_count  = 1

  ecs_service_connect_enabled   = true
  ecs_service_connect_namespace = module.service_connect_namespace.namespace_arn
  ecs_service_connect_services  = []

  ecs_service_additional_tags = {}

  depends_on = [module.ecs_task_match_worker, aws_cloudwatch_log_group.match_worker]
}

module "aurora" {
  source = "../../modules/rds/aurora"

  service_name = local.service_name
  env          = local.env

  vpc_id     = local.vpc_id
  subnet_ids = local.private_db_subnet_ids

  engine         = "aurora-postgresql"
  engine_version = "16.4"

  database_name   = "app"
  master_username = "meshica_admin"

  serverless_min_capacity = 0
  serverless_max_capacity = 3
  instance_count          = 1
  enable_http_endpoint    = true

  allowed_security_group_ids = concat(
    [
      module.ecs_go_security_group.security_group_id,
      module.ecs_python_security_group.security_group_id,
      module.ecs_match_worker_security_group.security_group_id
    ],
    var.enable_aurora_bastion ? [module.aurora_bastion_security_group[0].security_group_id] : []
  )

  backup_retention_period = 1

  skip_final_snapshot = true
  deletion_protection = false

  performance_insights_enabled = false
}

resource "aws_security_group_rule" "aurora_ingress_from_go_loadtest" {
  type                     = "ingress"
  security_group_id        = module.aurora.security_group_id
  source_security_group_id = module.ecs_go_loadtest_security_group.security_group_id
  protocol                 = "tcp"
  from_port                = module.aurora.port
  to_port                  = module.aurora.port
  description              = "Allow load-test Go API to connect to Aurora"
}
