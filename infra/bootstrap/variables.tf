variable "bucket_name" {
  type        = string
  description = "S3 State management bucket name"
}

variable "bucket_tags" {
  type        = map(string)
  description = "State management bucket tags"
  default = {
    type = "state-manager"
  }
}
