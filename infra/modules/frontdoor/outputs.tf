output "frontdoor_fqdn" {
  description = "統一フロントドアの FQDN"
  value       = local.frontdoor_fqdn
}

output "cloudfront_domain_name" {
  description = "CloudFront distribution domain name"
  value       = aws_cloudfront_distribution.frontdoor.domain_name
}

output "cloudfront_hosted_zone_id" {
  description = "CloudFront alias record 用 hosted zone id"
  value       = aws_cloudfront_distribution.frontdoor.hosted_zone_id
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution id"
  value       = aws_cloudfront_distribution.frontdoor.id
}

output "cloudfront_distribution_arn" {
  description = "CloudFront distribution arn"
  value       = aws_cloudfront_distribution.frontdoor.arn
}

output "viewer_certificate_arn" {
  description = "CloudFront viewer certificate arn"
  value       = aws_acm_certificate_validation.viewer.certificate_arn
}

output "waf_web_acl_arn" {
  description = "CloudFront に関連付く WAF Web ACL ARN"
  value       = aws_wafv2_web_acl.frontdoor.arn
}

output "bucket_name" {
  description = "画像格納用 S3 バケット名"
  value       = aws_s3_bucket.assets.bucket
}

output "bucket_arn" {
  description = "画像格納用 S3 バケット ARN"
  value       = aws_s3_bucket.assets.arn
}

output "image_path_prefix" {
  description = "画像配信の URL パス接頭辞"
  value       = local.image_path_prefix
}
