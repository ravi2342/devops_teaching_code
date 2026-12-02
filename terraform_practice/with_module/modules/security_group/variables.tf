# Security Group Module - variables.tf

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "ssh_allowed_cidrs" {
  description = "CIDR blocks allowed for SSH"
  type        = list(string)
}

variable "http_allowed_cidrs" {
  description = "CIDR blocks allowed for HTTP"
  type        = list(string)
}

variable "https_allowed_cidrs" {
  description = "CIDR blocks allowed for HTTPS"
  type        = list(string)
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment"
  type        = string
}
