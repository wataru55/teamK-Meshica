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
  description = "Bastion を配置する subnet ID"
}

variable "security_group_ids" {
  type        = list(string)
  description = "Bastion に関連付ける security group IDs"
}

variable "instance_type" {
  type        = string
  description = "Bastion EC2 instance type"
  default     = "t3.micro"
}

variable "key_name" {
  type        = string
  description = "SSH 接続に使う EC2 Key Pair 名"
}

variable "associate_eip" {
  type        = bool
  description = "Elastic IP を割り当てるか"
  default     = true
}

variable "enable_ssm" {
  type        = bool
  description = "AmazonSSMManagedInstanceCore を付与するか"
  default     = true
}

variable "root_volume_size" {
  type        = number
  description = "root volume size in GiB"
  default     = 16
}
