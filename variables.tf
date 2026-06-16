variable "aws_region" {
  description = "AWS region to deploy into"
  default     = "us-east-1"
}

variable "key_pair_name" {
  description = "Name of your existing AWS EC2 key pair (for SSH access)"
  type        = string
}