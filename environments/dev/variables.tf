variable "project_name" {
  type    = string
  default = "ecomerce-dev"
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.3.0/24"]
}

variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.2.0/24", "10.0.4.0/24"]
}

variable "availability_zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}
variable "ami_id" {
  type    = string
  default = "ami-0c7217cdde317cfec"
}

variable "key_name" {
  type    = string
  default = "ecomerce-dev-key"
}

variable "master_count" {
  type    = number
  default = 1
}

variable "worker_count" {
  type    = number
  default = 2
}

variable "db_username" {
  type    = string
  default = "ecomadmin"
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "db_port" {
  type    = number
  default = 27017
}

variable "redis_port" {
  type    = number
  default = 6379
}

variable "alb_port" {
  type    = number
  default = 80
}

variable "nodeport" {
  type    = number
  default = 30080
}

variable "backend_port" {
  type    = number
  default = 5000
}

variable "frontend_port" {
  type    = number
  default = 3000
}

variable "bucket_name" {
  type    = string
  default = "ecomerce-dev-images-12345"
}

variable "domain_name" {
  type    = string
  default = "ecomerce-dev.com"
}