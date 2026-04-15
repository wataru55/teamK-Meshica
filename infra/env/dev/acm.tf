data "aws_route53_zone" "alb" {
  count        = var.manage_alb_certificate ? 1 : 0
  name         = local.normalized_route53_zone_name
  private_zone = false
}

resource "aws_acm_certificate" "alb" {
  count             = var.manage_alb_certificate ? 1 : 0
  domain_name       = var.alb_domain_name
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "alb_certificate_validation" {
  for_each = var.manage_alb_certificate ? {
    for dvo in aws_acm_certificate.alb[0].domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  } : {}

  zone_id = data.aws_route53_zone.alb[0].zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]
}

resource "aws_acm_certificate_validation" "alb" {
  count                   = var.manage_alb_certificate ? 1 : 0
  certificate_arn         = aws_acm_certificate.alb[0].arn
  validation_record_fqdns = [for record in aws_route53_record.alb_certificate_validation : record.fqdn]
}

resource "aws_route53_record" "alb_alias_ipv4" {
  count   = var.alb_domain_name != "" ? 1 : 0
  zone_id = data.aws_route53_zone.alb[0].zone_id
  name    = var.alb_domain_name
  type    = "A"

  alias {
    name                   = module.alb.alb_fqdn
    zone_id                = module.alb.alb_zone_id
    evaluate_target_health = false
  }
}
