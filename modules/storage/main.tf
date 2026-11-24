locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
  }

  ecr_repositories = toset(["frontend", "backend"])
}

# ---------------- ECR ----------------
resource "aws_ecr_repository" "ecomerce-dev-ecr" {
  for_each = local.ecr_repositories

  name                 = "${var.project_name}-${each.key}"
  image_tag_mutability = "MUTABLE"
  force_delete         = var.ecr_force_delete

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = merge(local.common_tags, { Name = "${var.project_name}-${each.key}" })
}

# ---------------- S3 ----------------
resource "aws_s3_bucket" "ecomerce-dev-images" {
  bucket = var.bucket_name

  tags = merge(local.common_tags, { Name = var.bucket_name })
}

resource "aws_s3_bucket_public_access_block" "ecomerce-dev-images" {
  bucket = aws_s3_bucket.ecomerce-dev-images.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "ecomerce-dev-images" {
  bucket = aws_s3_bucket.ecomerce-dev-images.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}