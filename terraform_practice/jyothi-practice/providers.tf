terraform {
  backend "s3" {
    bucket       = "test-bucket-jyothi-34324"
    key          = "jyothi-practice/terraform.tfstate"
    region       = "ap-south-2"
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}
