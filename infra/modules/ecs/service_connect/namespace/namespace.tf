resource "aws_service_discovery_http_namespace" "namespace" {
  name        = local.namespace_name
  description = "Service Connect namespace for ${var.service_name}-${var.env}"

  tags = local.namespace_tags
}
