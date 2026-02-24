variable "vpc_cidr" {}
variable "public_subnets" {}
variable "private_subnets" {}
variable "availability_zones" {}
variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "ec2_sg_id" {
  type        = string
  description = "Security group for EC2 instances"
}

variable "alb_target_group_arn" {
  type        = string
  description = "ALB Target Group ARN"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "ami_id" {
  type        = string
  description = "AMI ID to launch EC2 instances"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "List of public subnet IDs to launch EC2 instances in"
}

variable "db_host" {
  type = string
  description = "RDS endpoint for the database"
}

variable "db_name" {
  type = string
  description = "Database name"
}

variable "db_username" {
  type = string
  description = "Database username"
}

variable "db_password" {
  type      = string
  sensitive = true
  description = "Database password"
}

