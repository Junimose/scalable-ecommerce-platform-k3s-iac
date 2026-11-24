variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "bucket_name" {
  type = string
}

variable "ecr_force_delete" {
  type    = bool
  default = true
}