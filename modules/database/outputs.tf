output "docdb_endpoint" {
  value = aws_docdb_cluster.ecomerce-dev-docdb.endpoint
}

output "docdb_port" {
  value = aws_docdb_cluster.ecomerce-dev-docdb.port
}

output "redis_endpoint" {
  value = aws_elasticache_cluster.ecomerce-dev-redis.cache_nodes[0].address
}

output "redis_port" {
  value = aws_elasticache_cluster.ecomerce-dev-redis.port
}