output "bucket" {
  description = "Bucket to upload site content to."
  value       = aws_s3_bucket.site.bucket
}

output "distribution_domain" {
  description = "Public URL of the site."
  value       = aws_cloudfront_distribution.site.domain_name
}
