# InternalS3 Module

A reusable Terraform wrapper around the official [terraform-aws-modules/s3-bucket/aws](https://registry.terraform.io/modules/terraform-aws-modules/s3-bucket/aws) module.

This wrapper provides standardized S3 bucket configuration and security defaults for application infrastructure.

## Features

- S3 bucket provisioning.
- Server-side encryption using SSE-S3 (AES256).
- Bucket versioning enabled by default.
- Public access protections.
- Bucket ownership controls.
- HTTPS-only access.
- Latest TLS policy enforcement.
- Configurable resource tags.
- Automatic lowercase conversion of bucket names.
- Prevents deletion of non-empty buckets by default.

## Requirements

| Name | Version |
|---|---|
| Terraform | >= 1.10.0 |
| AWS Provider | >= 6.44.0 |

## Usage

```hcl
module "app_storage" {
  source = "git::https://github.com/akilengineer/terraform-modules.git//modules/InternalS3?ref=v0.1.0"

  bucket_name = "My-Application-Prod"

  tags = {
    Application = "my-application"
    Environment = "prod"
    ManagedBy   = "Terraform"
  }
}
```

Bucket names are automatically converted to lowercase, and the `-s3` suffix is appended.

For example, `My-Application-Prod` becomes `my-application-prod-s3`.

## Inputs

| Name | Description | Type | Default |
|---|---|---|---|
| bucket_name | Name of the S3 bucket | string | Required |
| force_destroy | Allow deletion of non-empty buckets | bool | false |
| versioning_enabled | Enable bucket versioning | bool | true |
| tags | Tags applied to the bucket | map(string) | {} |
| attach_policy | Merge `policy` into the bucket policy | bool | false |
| policy | Additional bucket policy JSON | string | null |

## Adding to the Bucket Policy

An S3 bucket has a single bucket policy, and this module already manages it to enforce HTTPS. **Do not create a separate `aws_s3_bucket_policy` for a bucket made by this module.** Both resources would replace each other's policy on every apply.

Pass extra statements through the module instead. They are merged with the HTTPS-only rules into one policy:

```hcl
data "aws_iam_policy_document" "cloudfront_access" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${module.s3.bucket_arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [module.cloudfront.distribution_arn]
    }
  }
}

module "s3" {
  source = "git::https://github.com/akilengineer/terraform-modules.git//modules/InternalS3?ref=v0.1.3"

  bucket_name   = "my-application"
  attach_policy = true
  policy        = data.aws_iam_policy_document.cloudfront_access.json
}
```

`attach_policy` is a separate `true`/`false` setting rather than being inferred from `policy`, because `policy` is often unknown until apply, such as when it refers to a CloudFront distribution that doesn't exist yet. Terraform must know at plan time whether the policy resource exists.

## Outputs

| Name | Description |
|---|---|
| bucket_id | Name of the S3 bucket |
| bucket_arn | ARN of the S3 bucket |
| bucket_regional_domain_name | Regional domain name |
| bucket_region | AWS region |

## Security Defaults

The module enforces:

- Block all public access.
- BucketOwnerEnforced ownership.
- SSE-S3 encryption.
- HTTPS-only access.
- Latest TLS policy.

These settings are managed internally and are not exposed as optional security controls.

## Versioning

Applications should reference released versions of this internal module using Git tags rather than tracking the main branch.

## License

MIT