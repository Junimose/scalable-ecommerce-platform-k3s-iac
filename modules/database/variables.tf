variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "db_security_group_id" {
  type = string
}

variable "db_username" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "db_port" {
  type = number
}

variable "redis_port" {
  type = number
}

variable "docdb_instance_count" {
  type    = number
  default = 1
}

variable "docdb_instance_class" {
  type    = string
  default = "db.t3.medium"
}

variable "backup_retention_days" {
  type    = number
  default = 1
}

variable "skip_final_snapshot" {
  type    = bool
  default = true
}

variable "redis_engine_version" {
  type    = string
  default = "7.0"
}

variable "redis_node_type" {
  type    = string
  default = "cache.t3.micro"
}

variable "redis_node_count" {
  type    = number
  default = 1
}

variable "redis_parameter_group_name" {
  type    = string
  default = "default.redis7"
}