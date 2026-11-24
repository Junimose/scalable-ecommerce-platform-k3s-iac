locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
  }

  master_names = toset([
    for i in range(var.master_count) :
    var.master_count == 1 ? "${var.project_name}-master" : "${var.project_name}-master-${i + 1}"
  ])
  master_name_list = sort(tolist(local.master_names))

  worker_names = toset([
    for i in range(var.worker_count) : "${var.project_name}-worker-${i + 1}"
  ])
  worker_name_list = sort(tolist(local.worker_names))
}

# Key pair is created outside Terraform; it is only referenced here by name.
resource "aws_instance" "ecomerce-dev-master" {
  for_each = local.master_names

  ami                         = var.ami_id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = var.public_subnet_ids[index(local.master_name_list, each.key) % length(var.public_subnet_ids)]
  vpc_security_group_ids      = [var.master_security_group_id]
  iam_instance_profile        = var.instance_profile_name
  associate_public_ip_address = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = var.root_volume_type
    encrypted   = true
  }

  tags = merge(local.common_tags, { Name = each.key, Role = "master" })
}

# Workers sit in public subnets (no NAT gateway); their security group still
# only accepts traffic from the ALB and the master.
resource "aws_instance" "ecomerce-dev-worker" {
  for_each = local.worker_names

  ami                         = var.ami_id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = var.public_subnet_ids[index(local.worker_name_list, each.key) % length(var.public_subnet_ids)]
  vpc_security_group_ids      = [var.worker_security_group_id]
  iam_instance_profile        = var.instance_profile_name
  associate_public_ip_address = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = var.root_volume_type
    encrypted   = true
  }

  tags = merge(local.common_tags, { Name = each.key, Role = "worker" })
}