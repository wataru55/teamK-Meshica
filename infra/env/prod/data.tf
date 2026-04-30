# Common環境のstateを参照
data "terraform_remote_state" "common" {
  backend = "s3"
  config = {
    bucket = "terraform-state-fresh-k"
    key    = "common/terraform.tfstate"
    region = "ap-northeast-1"
  }
}

# prod-ecr環境のstateを参照（ECRリポジトリURLを取得）
data "terraform_remote_state" "prod_ecr" {
  backend = "s3"
  config = {
    bucket = "terraform-state-fresh-k"
    key    = "prod-ecr/terraform.tfstate"
    region = "ap-northeast-1"
  }
}

# ECSクラスター（このモジュールで作成したものを参照）
data "aws_ecs_cluster" "cluster" {
  cluster_name = module.ecs_cluster.cluster_name

  depends_on = [module.ecs_cluster]
}

# Goタスク定義（このモジュールで作成したものを参照）
data "aws_ecs_task_definition" "task_definition_go" {
  task_definition = module.ecs_task_go.task_family_name

  depends_on = [module.ecs_task_go]
}

# Pythonタスク定義（このモジュールで作成したものを参照）
data "aws_ecs_task_definition" "task_definition_python" {
  task_definition = module.ecs_task_python.task_family_name

  depends_on = [module.ecs_task_python]
}

data "aws_ecs_task_definition" "task_definition_match_worker" {
  task_definition = module.ecs_task_match_worker.task_family_name

  depends_on = [module.ecs_task_match_worker]
}
