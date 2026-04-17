module "ecr_web" {
  source       = "../../modules/ecr"
  service_name = local.service_name
  env          = local.env
  role         = "web"
}

module "ecr_python" {
  source       = "../../modules/ecr"
  service_name = local.service_name
  env          = local.env
  role         = "python"
}

module "ecr_go" {
  source       = "../../modules/ecr"
  service_name = local.service_name
  env          = local.env
  role         = "go"
}

module "github_oidc_provider" {
  source = "../../modules/iam/provider/oidc/github"
}

module "github_actions_role" {
  source                   = "../../modules/iam/role/oidc/github"
  service_name             = local.service_name
  env                      = local.env
  github_organization_name = var.github_organization_name
  github_repository_name   = var.github_repository_name
  inline_policy_documents = {
    "ImagePushWeb"    = module.ecr_web.image_push_policy_document
    "ImagePushPython" = module.ecr_python.image_push_policy_document
    "ImagePushGo"     = module.ecr_go.image_push_policy_document
  }

  depends_on = [module.github_oidc_provider]
}
