variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "alb_port" {
  type = number
}

variable "nodeport" {
  type = number
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "alb_security_group_id" {
  type = string
}

variable "worker_instance_ids" {
  type = map(string)
}

variable "health_check_path" {
  type    = string
  default = "/"
}

variable "health_check_matcher" {
  type    = string
  default = "200-399"
}