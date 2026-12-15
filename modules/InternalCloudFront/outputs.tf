output "distribution_id" {
  description = "ID of the CloudFront distribution."
  value       = module.cloudfront.cloudfront_distribution_id
}

output "distribution_arn" {
  description = "ARN of the CloudFront distribution."
  value       = module.cloudfront.cloudfront_distribution_arn
}

output "distribution_domain_name" {
  description = "Domain name assigned to the CloudFront distribution."
  value       = module.cloudfront.cloudfront_distribution_domain_name
}

output "distribution_hosted_zone_id" {
  description = "CloudFront hosted zone ID for Route 53 alias records."
  value       = module.cloudfront.cloudfront_distribution_hosted_zone_id
}