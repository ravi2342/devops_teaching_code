# Provider configuration for AWS with Remote S3 Backend
# Root module - uses modules for infrastructure components

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # S3 Remote Backend with File-based Locking
  backend "s3" {
    bucket  = "test-bucket-jyothi-34324" # CHANGE THIS to your S3 bucket
    key     = "ec2-deployment-modules/terraform.tfstate"
    region  = "ap-south-2" # Must match the region where the state bucket exists
    encrypt = true
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment  = var.environment
      Project      = var.project_name
      ManagedBy    = "Terraform"
      Architecture = "Modular"
    }
  }
}
