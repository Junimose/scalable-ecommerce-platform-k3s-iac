output "bucket_name" {
  value = aws_s3_bucket.ecomerce-dev-images.id
}

output "bucket_arn" {
  value = aws_s3_bucket.ecomerce-dev-images.arn
}

output "ecr_repository_urls" {
  value = { for k, r in aws_ecr_repository.ecomerce-dev-ecr : k => r.repository_url }
}