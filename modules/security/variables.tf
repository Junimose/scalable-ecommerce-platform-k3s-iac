variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "region" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "alb_port" {
  type = number
}

variable "nodeport" {
  type = number
}

variable "db_username" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "bucket_name" {
  type = string
}

# ---- module-level constants (kept here so nothing is hardcoded in main.tf) ----
variable "ssh_port" {
  type    = number
  default = 22
}

variable "k8s_api_port" {
  type    = number
  default = 6443
}

variable "kubelet_port" {
  type    = number
  default = 10250
}

variable "nodeport_range_from" {
  type    = number
  default = 30000
}

variable "nodeport_range_to" {
  type    = number
  default = 32767
}

# "-1" = all protocols; AWS requires from_port/to_port = 0 with it
variable "all_protocols" {
  type    = string
  default = "-1"
}

variable "any_port" {
  type    = number
  default = 0
}

variable "anywhere_cidr_blocks" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

# Restrict this to your own IP/VPN CIDR for anything beyond a throwaway dev setup
variable "admin_cidr_blocks" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

variable "secret_recovery_window_days" {
  type    = number
  default = 0
}