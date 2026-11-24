output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "master_public_ips" {
  value = module.ec2.master_public_ips
}

output "master_private_ips" {
  value = module.ec2.master_private_ips
}

output "worker_public_ips" {
  value = module.ec2.worker_public_ips
}

output "worker_private_ips" {
  value = module.ec2.worker_private_ips
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "target_group_arn" {
  value = module.alb.target_group_arn
}

output "ecr_repository_urls" {
  value = module.storage.ecr_repository_urls
}

output "s3_bucket_arn" {
  value = module.storage.bucket_arn
}

output "db_secret_arn" {
  value = module.security.secret_arn
}

output "log_group_name" {
  value = module.dns-monitoring.log_group_name
}

output "sns_topic_arn" {
  value = module.dns-monitoring.sns_topic_arn
}