output "replication_group_id" {
  description = "Valkey replication group ID"
  value       = aws_elasticache_replication_group.this.id
}

output "primary_endpoint_address" {
  description = "Valkey primary endpoint address"
  value       = aws_elasticache_replication_group.this.primary_endpoint_address
}

output "reader_endpoint_address" {
  description = "Valkey reader endpoint address"
  value       = aws_elasticache_replication_group.this.reader_endpoint_address
}

output "port" {
  description = "Valkey port"
  value       = var.port
}

output "security_group_id" {
  description = "Valkey security group ID"
  value       = aws_security_group.this.id
}

output "addr" {
  description = "Valkey address for application env"
  value       = "${aws_elasticache_replication_group.this.primary_endpoint_address}:${var.port}"
}
