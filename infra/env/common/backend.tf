terraform {
  backend "s3" {
    bucket = "terraform-state-fresh-k"
    key    = "common/terraform.tfstate"
    region = "ap-northeast-1"
  }
}
