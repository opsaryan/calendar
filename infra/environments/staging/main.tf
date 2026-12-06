terraform {
  backend "s3" {

  }
  required_providers {
    aws = {
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}
