# Variable defining

variable "vpc_cidr" {
  description = "VPC cidr block"
  type        = string
}

variable "public_subnets" {
  description = "public subnets cidrs"
  type        = map(string)
}

variable "private_subnets" {
  description = "private subnets cidrs"
  type        = map(string)
}

variable "availability_zones" {
  description = "list of available zones"
  type        = map(string)
}
