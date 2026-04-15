terraform {
  backend "s3" {
    bucket = "terraform-state-fresh-k"
    key    = "dev/terraform.tfstate"
    region = "ap-northeast-1"
  }
}
