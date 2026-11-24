variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "alb_arn_suffix" {
  type = string
}

variable "target_group_arn_suffix" {
  type = string
}

variable "instance_ids" {
  type = map(string)
}

# Set to your email to receive alarm notifications. Leave "" to create the topic with no subscriber.
variable "alert_email" {
  type    = string
  default = ""
}

variable "log_retention_days" {
  type    = number
  default = 14
}

variable "alarm_evaluation_periods" {
  type    = number
  default = 2
}

variable "alarm_period" {
  type    = number
  default = 300
}

variable "cpu_alarm_threshold" {
  type    = number
  default = 80
}

variable "alb_5xx_threshold" {
  type    = number
  default = 10
}

variable "unhealthy_host_threshold" {
  type    = number
  default = 0
}