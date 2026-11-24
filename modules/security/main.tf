data "aws_caller_identity" "current" {}

locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
  }

  account_id = data.aws_caller_identity.current.account_id

  sg_definitions = {
    alb    = { name = "${var.project_name}-sg-alb", description = "Security group for the ALB" }
    master = { name = "${var.project_name}-sg-master", description = "Security group for the Kubernetes master" }
    worker = { name = "${var.project_name}-sg-worker", description = "Security group for the Kubernetes workers" }
  }

  # Exactly one of cidr_blocks (non-empty) or source_sg (non-empty) is used per rule.
  sg_rules = {
    "alb-http" = {
      sg          = "alb", type = "ingress", protocol = "tcp"
      from_port   = var.alb_port, to_port = var.alb_port
      cidr_blocks = var.anywhere_cidr_blocks, source_sg = ""
    }
    "alb-to-worker-nodeport" = {
      sg          = "alb", type = "egress", protocol = "tcp"
      from_port   = var.nodeport, to_port = var.nodeport
      cidr_blocks = [], source_sg = "worker"
    }

    "master-ssh" = {
      sg          = "master", type = "ingress", protocol = "tcp"
      from_port   = var.ssh_port, to_port = var.ssh_port
      cidr_blocks = var.admin_cidr_blocks, source_sg = ""
    }
    "master-api-admin" = {
      sg          = "master", type = "ingress", protocol = "tcp"
      from_port   = var.k8s_api_port, to_port = var.k8s_api_port
      cidr_blocks = var.admin_cidr_blocks, source_sg = ""
    }
    "master-api-from-worker" = {
      sg          = "master", type = "ingress", protocol = "tcp"
      from_port   = var.k8s_api_port, to_port = var.k8s_api_port
      cidr_blocks = [], source_sg = "worker"
    }
    "master-kubelet-from-worker" = {
      sg          = "master", type = "ingress", protocol = "tcp"
      from_port   = var.kubelet_port, to_port = var.kubelet_port
      cidr_blocks = [], source_sg = "worker"
    }
    "master-egress-all" = {
      sg          = "master", type = "egress", protocol = var.all_protocols
      from_port   = var.any_port, to_port = var.any_port
      cidr_blocks = var.anywhere_cidr_blocks, source_sg = ""
    }

    "worker-ssh-from-master" = {
      sg          = "worker", type = "ingress", protocol = "tcp"
      from_port   = var.ssh_port, to_port = var.ssh_port
      cidr_blocks = [], source_sg = "master"
    }
    "worker-kubelet-from-master" = {
      sg          = "worker", type = "ingress", protocol = "tcp"
      from_port   = var.kubelet_port, to_port = var.kubelet_port
      cidr_blocks = [], source_sg = "master"
    }
    "worker-nodeport-range-from-alb" = {
      sg          = "worker", type = "ingress", protocol = "tcp"
      from_port   = var.nodeport_range_from, to_port = var.nodeport_range_to
      cidr_blocks = [], source_sg = "alb"
    }
    "worker-egress-all" = {
      sg          = "worker", type = "egress", protocol = var.all_protocols
      from_port   = var.any_port, to_port = var.any_port
      cidr_blocks = var.anywhere_cidr_blocks, source_sg = ""
    }

    # Intra-cluster traffic (CNI overlay, pod-to-pod, CoreDNS). Referenced by SG only.
    "worker-all-from-worker" = {
      sg          = "worker", type = "ingress", protocol = var.all_protocols
      from_port   = var.any_port, to_port = var.any_port
      cidr_blocks = [], source_sg = "worker"
    }
    "worker-all-from-master" = {
      sg          = "worker", type = "ingress", protocol = var.all_protocols
      from_port   = var.any_port, to_port = var.any_port
      cidr_blocks = [], source_sg = "master"
    }
    "master-all-from-worker" = {
      sg          = "master", type = "ingress", protocol = var.all_protocols
      from_port   = var.any_port, to_port = var.any_port
      cidr_blocks = [], source_sg = "worker"
    }
  }
}

# ---------------- Security Groups ----------------
resource "aws_security_group" "ecomerce-dev-sg" {
  for_each = local.sg_definitions

  name        = each.value.name
  description = each.value.description
  vpc_id      = var.vpc_id

  tags = merge(local.common_tags, { Name = each.value.name })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group_rule" "ecomerce-dev-sg-rules" {
  for_each = local.sg_rules

  security_group_id        = aws_security_group.ecomerce-dev-sg[each.value.sg].id
  type                     = each.value.type
  protocol                 = each.value.protocol
  from_port                = each.value.from_port
  to_port                  = each.value.to_port
  cidr_blocks              = length(each.value.cidr_blocks) > 0 ? each.value.cidr_blocks : null
  source_security_group_id = each.value.source_sg != "" ? aws_security_group.ecomerce-dev-sg[each.value.source_sg].id : null
}

# ---------------- IAM ----------------
data "aws_iam_policy_document" "ec2-assume-role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "ecomerce-dev-ec2-policy" {
  statement {
    sid       = "EcrAuth"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid = "EcrPull"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
    ]
    resources = ["arn:aws:ecr:${var.region}:${local.account_id}:repository/${var.project_name}-*"]
  }

  statement {
    sid       = "S3Objects"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["arn:aws:s3:::${var.bucket_name}/*"]
  }

  statement {
    sid       = "S3List"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::${var.bucket_name}"]
  }

  statement {
    sid       = "ReadDbSecrets"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [aws_secretsmanager_secret.ecomerce-dev-db-secrets.arn]
  }

  statement {
    sid = "WriteLogs"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogStreams",
    ]
    resources = ["arn:aws:logs:${var.region}:${local.account_id}:log-group:${var.project_name}-logs:*"]
  }
}

resource "aws_iam_role" "ecomerce-dev-ec2-role" {
  name               = "${var.project_name}-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.ec2-assume-role.json

  tags = merge(local.common_tags, { Name = "${var.project_name}-ec2-role" })
}

resource "aws_iam_policy" "ecomerce-dev-ec2-policy" {
  name   = "${var.project_name}-ec2-policy"
  policy = data.aws_iam_policy_document.ecomerce-dev-ec2-policy.json

  tags = merge(local.common_tags, { Name = "${var.project_name}-ec2-policy" })
}

resource "aws_iam_role_policy_attachment" "ecomerce-dev-ec2-attach" {
  role       = aws_iam_role.ecomerce-dev-ec2-role.name
  policy_arn = aws_iam_policy.ecomerce-dev-ec2-policy.arn
}

resource "aws_iam_instance_profile" "ecomerce-dev-ec2-profile" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.ecomerce-dev-ec2-role.name

  tags = merge(local.common_tags, { Name = "${var.project_name}-ec2-profile" })
}

# ---------------- Secrets Manager ----------------
resource "aws_secretsmanager_secret" "ecomerce-dev-db-secrets" {
  name                    = "${var.project_name}/db-secrets"
  recovery_window_in_days = var.secret_recovery_window_days

  tags = merge(local.common_tags, { Name = "${var.project_name}/db-secrets" })
}

resource "aws_secretsmanager_secret_version" "ecomerce-dev-db-secrets" {
  secret_id = aws_secretsmanager_secret.ecomerce-dev-db-secrets.id
  secret_string = jsonencode({
    username = var.db_username
    password = var.db_password
  })
}