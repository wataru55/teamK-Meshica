output "namespace_arn" {
  description = "ARN of the Service Discovery HTTP namespace"
  value       = aws_service_discovery_http_namespace.namespace.arn
}

output "namespace_id" {
  description = "ID of the Service Discovery HTTP namespace"
  value       = aws_service_discovery_http_namespace.namespace.id
}

output "namespace_name" {
  description = "Name of the Service Discovery HTTP namespace"
  value       = aws_service_discovery_http_namespace.namespace.name
}
