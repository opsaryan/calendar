variable "vpc_cidr" {
  type        = string
  description = "CIDR Block for K8S cluster VPC"
}

variable "private_subnets" {
  type        = list(string)
  description = "Private Subnets"
}

variable "public_subnets" {
  type        = list(string)
  description = "Public Subnets"
}

variable "project_name" {
  type        = string
  description = "Project Name"
}

variable "environment" {
  type    = string
  default = "Environment for the resource"
}
