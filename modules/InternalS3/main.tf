
module "s3_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.18.0"

  # Bucket configuration
  bucket        = "${lower(var.bucket_name)}-s3"
  force_destroy = var.force_destroy

  # Versioning
  versioning = {
    enabled = var.versioning_enabled
  }

  # Public access protection
  attach_public_policy = true

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  # Ownership controls
  control_object_ownership = true
  object_ownership         = "BucketOwnerEnforced"

  # Server-side encryption
  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  # Enforce secure transport
  attach_deny_insecure_transport_policy = true
  attach_require_latest_tls_policy      = true

  # Additional bucket policy supplied by the caller.
  # The community module merges it with the HTTPS-only rules above into a
  # single bucket policy, so callers must not create their own
  # aws_s3_bucket_policy for this bucket.
  attach_policy = var.attach_policy
  policy        = var.policy

  # Resource tags
  tags = var.tags
}
