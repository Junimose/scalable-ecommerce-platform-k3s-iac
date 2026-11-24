variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "ami_id" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "key_name" {
  type = string
}

variable "master_count" {
  type = number
}

variable "worker_count" {
  type = number
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "master_security_group_id" {
  type = string
}

variable "worker_security_group_id" {
  type = string
}

variable "instance_profile_name" {
  type = string
}

variable "root_volume_size" {
  type    = number
  default = 10
}

variable "root_volume_type" {
  type    = string
  default = "gp3"
}