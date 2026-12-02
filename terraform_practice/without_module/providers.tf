# Provider configuration for AWS with Remote S3 Backend
# State stored in AWS S3 with file-based locking
# Encrypted at rest, versioned for rollback capability

terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # S3 Remote Backend with File-based Locking
  # Locking: .terraform.lock.hcl (automatic, no DynamoDB needed)
  backend "s3" {
    bucket  = "my-terraform-state-bucket"        # CHANGE THIS to your S3 bucket
    key     = "ec2-deployment/terraform.tfstate" # State file path in bucket
    region  = "us-east-1"                        # AWS region
    encrypt = true                                # Enable encryption at rest
    # File-based locking enabled by default
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
      CreatedDate = timestamp()
    }
  }
}
