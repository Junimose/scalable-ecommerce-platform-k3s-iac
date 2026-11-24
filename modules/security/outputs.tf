output "security_group_ids" {
  value = { for k, sg in aws_security_group.ecomerce-dev-sg : k => sg.id }
}

output "instance_profile_name" {
  value = aws_iam_instance_profile.ecomerce-dev-ec2-profile.name
}

output "iam_role_arn" {
  value = aws_iam_role.ecomerce-dev-ec2-role.arn
}

output "secret_arn" {
  value = aws_secretsmanager_secret.ecomerce-dev-db-secrets.arn
}