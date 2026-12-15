# InternalCloudFront

## Overview

The `InternalCloudFront` module is an internal Terraform wrapper around the official [terraform-aws-modules/cloudfront/aws](https://registry.terraform.io/modules/terraform-aws-modules/cloudfront/aws/latest) module.

It provisions a CloudFront distribution designed to serve static website content stored in a private Amazon S3 bucket.

The module provides standardized configuration for:

- CloudFront distribution deployment.
- Amazon S3 origin integration.
- Origin Access Control (OAC) with AWS Signature Version 4.
- HTTPS-only viewer access.
- AWS-managed caching policy.
- Optional custom domain and ACM certificate support.
- Resource tagging.

## Architecture

The module uses CloudFront to distribute static website content from a private S3 origin.

CloudFront accesses the S3 bucket through Origin Access Control (OAC), avoiding the need to make the bucket publicly accessible.

## Upstream Module

| Property | Value |
|---|---|
| Upstream module | `terraform-aws-modules/cloudfront/aws` |
| Version | `6.8.0` |
| Terraform version | `>= 1.10.0` |
| AWS provider | `>= 6.51.0` |

## Usage

Reference this module from an application repository:

```hcl
module "cloudfront" {
  source = "git::https://github.com/akilengineer/terraform-modules.git//modules/InternalCloudFront?ref=v0.1.0"

  origin_domain_name = module.s3.bucket_regional_domain_name

  aliases        = var.aliases
  certificate_arn = var.certificate_arn

  comment     = "Static website distribution"
  price_class = "PriceClass_100"

  tags = {
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}
```

The S3 origin should use the bucket's regional domain name.

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `origin_domain_name` | Domain name of the S3 origin serving website content. | `string` | — | Yes |
| `aliases` | Alternate domain names associated with the distribution. | `list(string)` | `[]` | No |
| `certificate_arn` | ARN of the ACM certificate in `us-east-1`. | `string` | `null` | No |
| `default_root_object` | Default object returned for requests to the distribution root. | `string` | `"index.html"` | No |
| `price_class` | CloudFront price class controlling edge locations. | `string` | `"PriceClass_100"` | No |
| `comment` | Comment describing the distribution. | `string` | `"Managed by Terraform"` | No |
| `tags` | Tags applied to the CloudFront distribution. | `map(string)` | `{}` | No |

## Outputs

| Name | Description |
|---|---|
| `distribution_id` | ID of the CloudFront distribution. |
| `distribution_arn` | ARN of the CloudFront distribution. |
| `distribution_domain_name` | Domain name assigned to the distribution. |
| `distribution_hosted_zone_id` | CloudFront hosted zone ID for Route 53 alias records. |

## Security Configuration

The module applies the following configuration:

- S3 origin accessed through Origin Access Control (OAC).
- SigV4 request signing enabled.
- Viewer requests redirected to HTTPS.
- IPv6 enabled.
- AWS-managed `Managed-CachingOptimized` cache policy.
- Minimum TLS version `TLSv1.2_2021` when using a custom ACM certificate.
- Private S3 origin rather than public bucket access.

The application repository must configure the corresponding S3 bucket policy to allow access from the CloudFront distribution.

## Custom Domain Requirements

When using a custom domain:

1. The domain must be configured as a CloudFront alias.
2. An ACM certificate covering the domain must be issued in `us-east-1`.
3. The certificate ARN must be supplied through `certificate_arn`.
4. DNS records must point the custom domain to the CloudFront distribution.

When no custom certificate is provided, CloudFront uses its default certificate and assigned `cloudfront.net` domain.

## Price Classes

| Value | Coverage |
|---|---|
| `PriceClass_100` | North America and Europe |
| `PriceClass_200` | North America, Europe, Asia, Middle East and Africa |
| `PriceClass_All` | All CloudFront edge locations |

The default is `PriceClass_100` to provide a lower-cost starting configuration.

## Versioning

This module pins the upstream CloudFront module version to `6.8.0`.

Application repositories should reference a released version of the internal module using a Git tag.

## License

This project is licensed under the MIT License.