variable "vpc_id" {
  description = "Creating SGs inside specific VPC, using VPC ID"
  type        = string
}

variable "my_ip" {
  description = "Allowing ssh only from my PC's ip"
  type        = string
}

variable "db_port" {
  description = "Database port 3306 for MySQL/Arrora"
  type        = number
  default     = 3306
}
