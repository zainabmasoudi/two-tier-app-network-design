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
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  type        = string
  description = "AMI ID to launch EC2 instances"
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs to launch EC2 instances in"
  type        = list(string)
}
variable "db_host" {
  type = string
}

variable "db_name" {
  type = string
}

variable "db_user" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}
