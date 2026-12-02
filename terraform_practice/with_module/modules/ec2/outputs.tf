# EC2 Module - outputs.tf

output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.main.id
}

output "instance_arn" {
  description = "EC2 instance ARN"
  value       = aws_instance.main.arn
}

output "instance_public_ip" {
  description = "Instance public IP"
  value       = aws_instance.main.public_ip
}

output "instance_private_ip" {
  description = "Instance private IP"
  value       = aws_instance.main.private_ip
}

output "elastic_ip" {
  description = "Elastic IP address"
  value       = aws_eip.main.public_ip
}

output "elastic_ip_id" {
  description = "Elastic IP allocation ID"
  value       = aws_eip.main.id
}
