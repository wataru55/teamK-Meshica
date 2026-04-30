terraform {
  backend "s3" {
    bucket = "terraform-state-fresh-k"
    key    = "prod/terraform.tfstate"
    region = "ap-northeast-1"
  }
}
