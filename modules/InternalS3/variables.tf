
variable "bucket_name" {
  description = "Name of the S3 bucket."
  type        = string

  validation {
    condition     = length(var.bucket_name) >= 3 && length(var.bucket_name) <= 63
    error_message = "The bucket name must be between 3 and 63 characters."
  }
}

variable "force_destroy" {
  description = "Allow Terraform to delete a bucket containing objects."
  type        = bool
  default     = false
}

variable "versioning_enabled" {
  description = "Enable versioning for the S3 bucket."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply to the S3 bucket."
  type        = map(string)
  default     = {}
}

variable "attach_policy" {
  description = "Merge the JSON in `policy` into the bucket policy alongside the module's HTTPS-only rules."
  type        = bool
  default     = false
}

variable "policy" {
  description = "Additional bucket policy JSON, such as CloudFront read access. Used only when attach_policy is true."
  type        = string
  default     = null

  validation {
    condition     = !var.attach_policy || var.policy != null
    error_message = "When attach_policy is true, policy must contain a bucket policy JSON document."
  }
}
