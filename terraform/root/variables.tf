variable "project_name" {
  type    = string
  default = "taskapp"
}

variable "environment" {
  type    = string
  default = "production"
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "domain_name" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}
