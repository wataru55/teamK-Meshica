terraform {
  backend "s3" {
    bucket = "terraform-state-fresh-k"
    key    = "prod-ecr/terraform.tfstate"
    region = "ap-northeast-1"
  }
}
