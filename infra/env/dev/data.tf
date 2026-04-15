# Common環境のstateを参照
data "terraform_remote_state" "common" {
  backend = "s3"
  config = {
    bucket = "terraform-state-fresh-k"
    key    = "common/terraform.tfstate"
    region = "ap-northeast-1"
  }
}

# ECSクラスター（このモジュールで作成したものを参照）
data "aws_ecs_cluster" "cluster" {
  cluster_name = module.ecs_cluster.cluster_name

  depends_on = [module.ecs_cluster]
}

# ECSタスク定義（このモジュールで作成したものを参照）
data "aws_ecs_task_definition" "task_definition" {
  task_definition = module.ecs_task.task_family_name

  depends_on = [module.ecs_task]
}
