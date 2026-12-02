# Security Group for Web Server
resource "aws_security_group" "web_sg" {
  name_prefix = "${var.project_name}-${var.environment}-web-"
  description = "Security group for web server instance"
  vpc_id      = aws_vpc.main_vpc.id

  tags = {
    Name        = "${var.project_name}-${var.environment}-web-sg"
    Environment = var.environment
  }
}

# Inbound Rule: Allow SSH
resource "aws_security_group_rule" "allow_ssh" {
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = var.ssh_allowed_cidrs
  security_group_id = aws_security_group.web_sg.id
  description       = "Allow SSH access"
}

# Inbound Rule: Allow HTTP
resource "aws_security_group_rule" "allow_http" {
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = var.http_allowed_cidrs
  security_group_id = aws_security_group.web_sg.id
  description       = "Allow HTTP traffic"
}

# Inbound Rule: Allow HTTPS
resource "aws_security_group_rule" "allow_https" {
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = var.https_allowed_cidrs
  security_group_id = aws_security_group.web_sg.id
  description       = "Allow HTTPS traffic"
}

# Outbound Rule: Allow all outbound traffic
resource "aws_security_group_rule" "allow_all_outbound" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.web_sg.id
  description       = "Allow all outbound traffic"
}
