# Root Module Variables File

aws_region   = "ap-south-1"
environment  = "dev"
project_name = "myapp"

# VPC
vpc_cidr          = "10.0.0.0/16"
availability_zone = "ap-south-1a"

# EC2
instance_type = "t3.micro"
key_name      = "my-key-pair" # CHANGE THIS

# Security Groups
ssh_allowed_cidrs   = ["0.0.0.0/0"]
http_allowed_cidrs  = ["0.0.0.0/0"]
https_allowed_cidrs = ["0.0.0.0/0"]
