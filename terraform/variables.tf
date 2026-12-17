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
