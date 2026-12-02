# Root Module Outputs

# VPC Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_id" {
  description = "Public subnet ID"
  value       = module.vpc.public_subnet_id
}

output "private_subnet_id" {
  description = "Private subnet ID"
  value       = module.vpc.private_subnet_id
}

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = module.vpc.internet_gateway_id
}

# Security Group Outputs
output "security_group_id" {
  description = "Security group ID"
  value       = module.security_group.security_group_id
}

# IAM Outputs
output "iam_role_arn" {
  description = "IAM role ARN"
  value       = module.iam.iam_role_arn
}

output "instance_profile_arn" {
  description = "Instance profile ARN"
  value       = module.iam.instance_profile_arn
}

# EC2 Outputs
output "instance_id" {
  description = "EC2 instance ID"
  value       = module.ec2.instance_id
}

output "instance_public_ip" {
  description = "Instance public IP"
  value       = module.ec2.instance_public_ip
}

output "instance_private_ip" {
  description = "Instance private IP"
  value       = module.ec2.instance_private_ip
}

output "ssh_command" {
  description = "SSH command to connect"
  value       = "ssh -i <your-key.pem> ec2-user@${module.ec2.instance_public_ip}"
}
