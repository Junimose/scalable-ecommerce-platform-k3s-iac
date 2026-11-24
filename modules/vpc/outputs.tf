output "vpc_id" {
  value = aws_vpc.ecomerce-dev-vpc.id
}

output "vpc_cidr_block" {
  value = aws_vpc.ecomerce-dev-vpc.cidr_block
}

output "public_subnet_ids" {
  value = [for az in var.availability_zones : aws_subnet.ecomerce-dev-public[az].id]
}

output "private_subnet_ids" {
  value = [for az in var.availability_zones : aws_subnet.ecomerce-dev-private[az].id]
}