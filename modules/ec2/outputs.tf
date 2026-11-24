output "master_instance_ids" {
  value = { for k, i in aws_instance.ecomerce-dev-master : k => i.id }
}

output "master_public_ips" {
  value = { for k, i in aws_instance.ecomerce-dev-master : k => i.public_ip }
}

output "master_private_ips" {
  value = { for k, i in aws_instance.ecomerce-dev-master : k => i.private_ip }
}

output "worker_instance_ids" {
  value = { for k, i in aws_instance.ecomerce-dev-worker : k => i.id }
}

output "worker_public_ips" {
  value = { for k, i in aws_instance.ecomerce-dev-worker : k => i.public_ip }
}

output "worker_private_ips" {
  value = { for k, i in aws_instance.ecomerce-dev-worker : k => i.private_ip }
}

output "instance_ids" {
  value = merge(
    { for k, i in aws_instance.ecomerce-dev-master : k => i.id },
    { for k, i in aws_instance.ecomerce-dev-worker : k => i.id }
  )
}