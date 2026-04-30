terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = "~> 5.0"
      configuration_aliases = [aws.us_east_1]
    }
  }
}

locals {
  normalized_zone_name = "${trimsuffix(var.route53_zone_name, ".")}."
  frontdoor_fqdn       = var.record_name == "" ? trimsuffix(local.normalized_zone_name, ".") : "${var.record_name}.${trimsuffix(local.normalized_zone_name, ".")}"
  bucket_name          = lower("${var.service_name}-${var.env}-image-assets")
  api_origin_id        = "${var.service_name}-${var.env}-alb-origin"
  image_origin_id      = "${var.service_name}-${var.env}-image-origin"
  metric_prefix        = replace("${var.service_name}-${var.env}-frontdoor", "-", "")
  image_path_prefix    = trimsuffix(var.image_path_pattern, "*")
}

data "aws_route53_zone" "selected" {
  name         = local.normalized_zone_name
  private_zone = false
}

data "aws_cloudfront_cache_policy" "api" {
  name = "Managed-CachingDisabled"
}

data "aws_cloudfront_cache_policy" "image" {
  name = var.image_cache_policy_name
}

data "aws_cloudfront_origin_request_policy" "api" {
  name = "Managed-AllViewerExceptHostHeader"
}

resource "aws_s3_bucket" "assets" {
  bucket        = local.bucket_name
  force_destroy = var.bucket_force_destroy
}

resource "aws_s3_bucket_versioning" "assets" {
  bucket = aws_s3_bucket.assets.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "assets" {
  bucket = aws_s3_bucket.assets.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "assets" {
  bucket = aws_s3_bucket.assets.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_cors_configuration" "assets" {
  bucket = aws_s3_bucket.assets.id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["POST"]
    allowed_origins = var.image_upload_cors_allowed_origins
    expose_headers  = ["ETag"]
    max_age_seconds = 3000
  }
}

resource "aws_acm_certificate" "viewer" {
  provider          = aws.us_east_1
  domain_name       = local.frontdoor_fqdn
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "viewer_certificate_validation" {
  for_each = {
    for dvo in aws_acm_certificate.viewer.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  zone_id = data.aws_route53_zone.selected.zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]

  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "viewer" {
  provider                = aws.us_east_1
  certificate_arn         = aws_acm_certificate.viewer.arn
  validation_record_fqdns = [for record in aws_route53_record.viewer_certificate_validation : record.fqdn]
}

resource "aws_wafv2_web_acl" "frontdoor" {
  provider    = aws.us_east_1
  name        = "${var.service_name}-${var.env}-frontdoor"
  description = "Protects the unified CloudFront distribution"
  scope       = "CLOUDFRONT"

  default_action {
    allow {}
  }

  rule {
    name     = "AWSManagedRulesAmazonIpReputationList"
    priority = 10

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesAmazonIpReputationList"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${local.metric_prefix}IpReputation"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWSManagedRulesCommonRuleSet"
    priority = 20

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${local.metric_prefix}Common"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWSManagedRulesKnownBadInputsRuleSet"
    priority = 30

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${local.metric_prefix}KnownBadInputs"
      sampled_requests_enabled   = true
    }
  }

  dynamic "rule" {
    for_each = var.waf_enable_bot_control ? [1] : []

    content {
      name     = "AWSManagedRulesBotControlRuleSet"
      priority = 40

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          name        = "AWSManagedRulesBotControlRuleSet"
          vendor_name = "AWS"
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.metric_prefix}BotControl"
        sampled_requests_enabled   = true
      }
    }
  }

  rule {
    name     = "RateLimitByIp"
    priority = 100

    action {
      block {}
    }

    statement {
      rate_based_statement {
        aggregate_key_type = "IP"
        limit              = var.waf_rate_limit
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${local.metric_prefix}RateLimit"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${local.metric_prefix}WebAcl"
    sampled_requests_enabled   = true
  }
}

resource "aws_cloudfront_origin_access_control" "assets" {
  name                              = "${var.service_name}-${var.env}-image-assets"
  description                       = "OAC for image asset delivery"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_function" "strip_image_path_prefix" {
  name    = "${var.service_name}-${var.env}-strip-image-path-prefix"
  runtime = "cloudfront-js-1.0"
  comment = "Removes ${local.image_path_prefix} before forwarding image requests to S3"
  publish = true
  code    = <<-EOT
function handler(event) {
    var request = event.request;
    var prefix = "${local.image_path_prefix}";

    if (request.uri.indexOf(prefix) === 0) {
        request.uri = "/" + request.uri.substring(prefix.length);
    }

    return request;
}
EOT
}

resource "aws_cloudfront_distribution" "frontdoor" {
  enabled         = true
  is_ipv6_enabled = true
  comment         = "${var.service_name}-${var.env} unified front door"
  aliases         = [local.frontdoor_fqdn]
  price_class     = var.price_class
  web_acl_id      = aws_wafv2_web_acl.frontdoor.arn

  origin {
    domain_name = var.api_origin_domain_name
    origin_id   = local.api_origin_id

    custom_header {
      name  = var.api_origin_custom_header_name
      value = var.api_origin_custom_header_value
    }

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = var.api_origin_protocol_policy
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  origin {
    domain_name              = aws_s3_bucket.assets.bucket_regional_domain_name
    origin_id                = local.image_origin_id
    origin_access_control_id = aws_cloudfront_origin_access_control.assets.id
  }

  default_cache_behavior {
    allowed_methods          = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods           = ["GET", "HEAD", "OPTIONS"]
    compress                 = true
    target_origin_id         = local.api_origin_id
    viewer_protocol_policy   = "redirect-to-https"
    cache_policy_id          = data.aws_cloudfront_cache_policy.api.id
    origin_request_policy_id = data.aws_cloudfront_origin_request_policy.api.id
  }

  ordered_cache_behavior {
    path_pattern           = var.image_path_pattern
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD", "OPTIONS"]
    compress               = true
    target_origin_id       = local.image_origin_id
    viewer_protocol_policy = "redirect-to-https"
    cache_policy_id        = data.aws_cloudfront_cache_policy.image.id

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.strip_image_path_prefix.arn
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.viewer.certificate_arn
    minimum_protocol_version = "TLSv1.2_2021"
    ssl_support_method       = "sni-only"
  }

  depends_on = [aws_acm_certificate_validation.viewer]
}

data "aws_iam_policy_document" "assets_bucket_policy" {
  statement {
    sid    = "AllowCloudFrontServicePrincipalReadOnly"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions = ["s3:GetObject"]

    resources = ["${aws_s3_bucket.assets.arn}/*"]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.frontdoor.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "assets" {
  bucket = aws_s3_bucket.assets.id
  policy = data.aws_iam_policy_document.assets_bucket_policy.json
}

resource "aws_route53_record" "frontdoor_alias_ipv4" {
  zone_id = data.aws_route53_zone.selected.zone_id
  name    = local.frontdoor_fqdn
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.frontdoor.domain_name
    zone_id                = aws_cloudfront_distribution.frontdoor.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "frontdoor_alias_ipv6" {
  zone_id = data.aws_route53_zone.selected.zone_id
  name    = local.frontdoor_fqdn
  type    = "AAAA"

  alias {
    name                   = aws_cloudfront_distribution.frontdoor.domain_name
    zone_id                = aws_cloudfront_distribution.frontdoor.hosted_zone_id
    evaluate_target_health = false
  }
}
