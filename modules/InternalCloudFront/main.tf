module "cloudfront" {
  source  = "terraform-aws-modules/cloudfront/aws"
  version = "6.8.0"

  # Distribution configuration
  enabled             = true
  comment             = var.comment
  aliases             = var.aliases
  default_root_object = var.default_root_object
  price_class         = var.price_class
  is_ipv6_enabled     = true

  # S3 origin access control
  origin_access_control = {
    s3 = {
      description      = "CloudFront access to S3"
      origin_type      = "s3"
      signing_behavior = "always"
      signing_protocol = "sigv4"
    }
  }

  # S3 origin
  origin = {
    s3 = {
      domain_name               = var.origin_domain_name
      origin_access_control_key = "s3"
    }
  }

  # Default cache behavior
  default_cache_behavior = {
    target_origin_id       = "s3"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD", "OPTIONS"]
    cached_methods  = ["GET", "HEAD"]

    compress          = true
    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  }

  # Viewer certificate
  viewer_certificate = var.certificate_arn != null ? {
    acm_certificate_arn      = var.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
    } : {
    cloudfront_default_certificate = true
  }

  # Resource tags
  tags = var.tags
}