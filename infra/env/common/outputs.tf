output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "vpc_name" {
  description = "VPC Name"
  value       = module.vpc.vpc_name
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs (for ECS)"
  value       = module.vpc.private_subnet_ids
}

output "private_db_subnet_ids" {
  description = "Private DB subnet IDs (for RDS)"
  value       = module.vpc.private_db_subnet_ids
}

output "public_subnets" {
  description = "Public subnets (AZ => ID)"
  value       = module.vpc.public_subnets
}

output "private_subnets" {
  description = "Private subnets (AZ => ID)"
  value       = module.vpc.private_subnets
}

output "private_db_subnets" {
  description = "Private DB subnets (AZ => ID)"
  value       = module.vpc.private_db_subnets
}
