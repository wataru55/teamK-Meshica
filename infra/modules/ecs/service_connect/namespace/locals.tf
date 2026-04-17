locals {
  namespace_name = "${var.service_name}-${var.env}.local"

  namespace_tags = {
    Name        = local.namespace_name
    ServiceName = var.service_name
    Environment = var.env
    ManagedBy   = "Terraform"
  }
}
