locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
  }

  docdb_instances = toset([for i in range(var.docdb_instance_count) : tostring(i + 1)])
}

# ---------------- DocumentDB ----------------
resource "aws_docdb_subnet_group" "ecomerce-dev-docdb-subnet-group" {
  name       = "${var.project_name}-docdb-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = merge(local.common_tags, { Name = "${var.project_name}-docdb-subnet-group" })
}

resource "aws_docdb_cluster" "ecomerce-dev-docdb" {
  cluster_identifier      = "${var.project_name}-docdb"
  engine                  = "docdb"
  master_username         = var.db_username
  master_password         = var.db_password
  port                    = var.db_port
  db_subnet_group_name    = aws_docdb_subnet_group.ecomerce-dev-docdb-subnet-group.name
  vpc_security_group_ids  = [var.db_security_group_id]
  storage_encrypted       = true
  backup_retention_period = var.backup_retention_days
  skip_final_snapshot     = var.skip_final_snapshot

  tags = merge(local.common_tags, { Name = "${var.project_name}-docdb" })
}

resource "aws_docdb_cluster_instance" "ecomerce-dev-docdb-instance" {
  for_each = local.docdb_instances

  identifier         = "${var.project_name}-docdb-${each.key}"
  cluster_identifier = aws_docdb_cluster.ecomerce-dev-docdb.id
  instance_class     = var.docdb_instance_class

  tags = merge(local.common_tags, { Name = "${var.project_name}-docdb-${each.key}" })
}

# ---------------- ElastiCache Redis ----------------
resource "aws_elasticache_subnet_group" "ecomerce-dev-redis-subnet-group" {
  name       = "${var.project_name}-redis-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = merge(local.common_tags, { Name = "${var.project_name}-redis-subnet-group" })
}

resource "aws_elasticache_cluster" "ecomerce-dev-redis" {
  cluster_id           = "${var.project_name}-redis"
  engine               = "redis"
  engine_version       = var.redis_engine_version
  node_type            = var.redis_node_type
  num_cache_nodes      = var.redis_node_count
  parameter_group_name = var.redis_parameter_group_name
  port                 = var.redis_port
  subnet_group_name    = aws_elasticache_subnet_group.ecomerce-dev-redis-subnet-group.name
  security_group_ids   = [var.db_security_group_id]

  tags = merge(local.common_tags, { Name = "${var.project_name}-redis" })
}