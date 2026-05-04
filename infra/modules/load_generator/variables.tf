variable "service_name" {
  type        = string
  description = "サービス名"
}

variable "env" {
  type        = string
  description = "環境識別子"
}

variable "subnet_id" {
  type        = string
  description = "Load generator EC2 を配置する subnet ID"
}

variable "security_group_ids" {
  type        = list(string)
  description = "Load generator EC2 に関連付ける security group IDs"
}

variable "instance_type" {
  type        = string
  description = "Load generator EC2 instance type"
  default     = "c7i.large"
}

variable "key_name" {
  type        = string
  description = "SSH 接続に使う EC2 Key Pair 名。SSM のみで接続する場合は空文字"
  default     = ""
}

variable "associate_public_ip_address" {
  type        = bool
  description = "Public IP を割り当てるか。SSM 接続を前提に通常は false"
  default     = false
}

variable "root_volume_size" {
  type        = number
  description = "root volume size in GiB"
  default     = 32
}

variable "artifact_bucket_name" {
  type        = string
  description = "Load generator が runner artifact を読み書きする S3 bucket 名。空文字の場合は S3 権限を付与しない"
  default     = ""
}

variable "artifact_prefix" {
  type        = string
  description = "Load generator が runner artifact を読み書きする S3 prefix"
  default     = "loadtest-artifacts/dev"
}
