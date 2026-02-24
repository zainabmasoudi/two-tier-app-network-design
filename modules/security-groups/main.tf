# ALB SG
resource "aws_security_group" "alb_sg" {
  name        = "ha_alb_sg"
  description = "Allow HTTP from anywhere"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "ha_alb_sg" }
}

# EC2 SG
resource "aws_security_group" "ec2_sg" {
  name        = "ha_web_sg"
  description = "Allow HTTP from ALB and SSH from my IP"
  vpc_id      = var.vpc_id

  # SSH from my IP
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "ha_web_sg" }
}

# SG-to-SG rule: allow HTTP from ALB SG to EC2 SG
resource "aws_security_group_rule" "alb_to_ec2" {
  type                     = "ingress"
  from_port                = 80
  to_port                  = 80
  protocol                 = "tcp"
  security_group_id        = aws_security_group.ec2_sg.id
  source_security_group_id = aws_security_group.alb_sg.id
}

# RDS SG
resource "aws_security_group" "rds_sg" {
  name        = "ha_db_sg"
  description = "Allow DB access from EC2"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "ha_db_sg" }
}

# SG-to-SG rule: allow DB access from EC2 SG to RDS SG, least privelege
resource "aws_security_group_rule" "ec2_to_rds" {
  type                     = "ingress"
  from_port                = var.db_port
  to_port                  = var.db_port
  protocol                 = "tcp"
  security_group_id        = aws_security_group.rds_sg.id
  source_security_group_id = aws_security_group.ec2_sg.id
}