variable "vpc_cidr_block" {
  type        = string
  default     = "10.0.0.0/16"
  description = "VPCに割り当てるCIDRブロックを記述します"
}

variable "service_name" {
  type        = string
  description = "サービス名を指定します"
}

variable "env" {
  type        = string
  description = "環境識別子（dev, stg, prod）"
}

variable "subnet_cidrs" {
  description = "サブネットごとのCIDR指定"
  type = object({
    public     = list(string)
    private    = list(string)
    private_db = optional(list(string), [])
  })

  # 可用性のためのバリデーション(パブリック、プライベートで複数サブネットを作成)
  validation {
    condition     = length(var.subnet_cidrs.public) >= 2
    error_message = "For availability, set more than or equal to 2 public subnet cidrs."
  }
  validation {
    condition     = length(var.subnet_cidrs.private) >= 2
    error_message = "For availability, set more than or equal to 2 private subnet cidrs."
  }

  validation {
    condition     = length(var.subnet_cidrs.public) == length(var.subnet_cidrs.private)
    error_message = "Redundancy of public subnet and private subnet must be same."
  }

  validation {
    condition     = length(var.subnet_cidrs.private_db) == 0 || length(var.subnet_cidrs.private_db) >= 2
    error_message = "For availability, set more than or equal to 2 private_db subnet cidrs."
  }
}

variable "igw_additional_tags" {
  description = "インターネットゲートウェイに付与したい追加タグ(Name, Env, VpcId 除く)"
  type        = map(string)
  default     = {}
  validation {
    condition     = length(setintersection(keys(var.igw_additional_tags), ["Name", "Env", "VpcId"])) == 0
    error_message = "Key names, Name and Env, VpcId are reserved. Not allowed to use them."
  }
}

variable "nat_gateway_mode" {
  description = "NAT Gateway の配置モード。per_az は AZ ごと、single は 1 台のみ作成"
  type        = string
  default     = "per_az"

  validation {
    condition     = contains(["per_az", "single"], var.nat_gateway_mode)
    error_message = "nat_gateway_mode must be either per_az or single."
  }
}

variable "primary_nat_gateway_az" {
  description = "single モードで利用する NAT Gateway の AZ。null の場合は最初の public subnet の AZ を利用"
  type        = string
  default     = null
  nullable    = true
}
