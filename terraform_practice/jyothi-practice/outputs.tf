output "instance_id" {
  value = aws_instance.myec2[*].id
}

output "instance_public_ip" {
  value = aws_instance.myec2[*].public_ip
}