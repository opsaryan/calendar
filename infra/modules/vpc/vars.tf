variable "vpc_cidr" {
  type        = string
  description = "CIDR Block for K8S cluster VPC"
}

variable "project_name" {
  type        = string
  description = "Project Name"
}

variable "environment" {
  type    = string
  default = "Environment for the resource"
}
