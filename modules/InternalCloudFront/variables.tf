variable "origin_domain_name" {
  description = "Domain name of the origin serving content through CloudFront."
  type        = string
}

variable "aliases" {
  description = "Alternate domain names associated with the CloudFront distribution."
  type        = list(string)
  default     = []
}

variable "default_root_object" {
  description = "Object CloudFront returns when a viewer requests the distribution root."
  type        = string
  default     = "index.html"
}

variable "price_class" {
  description = "CloudFront price class controlling the edge locations used."
  type        = string
  default     = "PriceClass_100"
}

variable "comment" {
  description = "Comment describing the CloudFront distribution."
  type        = string
  default     = "Managed by Terraform"
}

variable "certificate_arn" {
  description = "ARN of the ACM certificate in us-east-1 for the custom domain."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to the CloudFront distribution."
  type        = map(string)
  default     = {}
}