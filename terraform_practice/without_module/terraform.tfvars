# Terraform Variables File Example
# Copy this file to terraform.tfvars and update values for your environment

aws_region     = "us-east-1"
environment    = "dev"
project_name   = "myapp"

# VPC and Network Configuration
vpc_cidr              = "10.0.0.0/16"
public_subnet_cidr    = "10.0.1.0/24"
private_subnet_cidr   = "10.0.2.0/24"
availability_zone     = "us-east-1a"

# EC2 Instance Configuration
# AMI ID is now fetched dynamically using data source (latest Ubuntu 22.04 LTS)
instance_type      = "t3.micro"
key_name           = "my-key-pair"           # Replace with your EC2 Key Pair name
root_volume_size   = 20
ebs_encryption_enabled = true

# Elastic IP Configuration
associate_elastic_ip = true

# Security Group Configuration
# WARNING: Using 0.0.0.0/0 allows access from anywhere. Restrict for production!
ssh_allowed_cidrs  = ["0.0.0.0/0"]
http_allowed_cidrs = ["0.0.0.0/0"]
https_allowed_cidrs = ["0.0.0.0/0"]

# Tags
tags = {
  ManagedBy   = "Terraform"
  CostCenter  = "Engineering"
  CreatedDate = "2024-01-01"
}
