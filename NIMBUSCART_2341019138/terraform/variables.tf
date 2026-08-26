variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "app_vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "data_vpc_cidr" {
  type    = string
  default = "10.1.0.0/16"
}

variable "db_password" {
  type      = string
  default   = "SecurePassword123!"
  sensitive = true
}
