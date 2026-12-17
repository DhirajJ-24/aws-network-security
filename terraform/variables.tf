variable "aws_region" {
  description = "AWS region where everything is built"
  type        = string
  default     = "ap-south-1" # Mumbai
}

variable "project_name" {
  description = "Used in resource names and tags"
  type        = string
  default     = "aws-network-security"
}

variable "app_vpc_cidr" {
  description = "IP range for the app VPC"
  type        = string
  default     = "10.10.0.0/16"
}

variable "data_vpc_cidr" {
  description = "IP range for the data VPC"
  type        = string
  default     = "10.20.0.0/16"
}
