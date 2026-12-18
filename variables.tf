variable "aws_region" {
  description = "AWS region for SELVA infrastructure"
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Name of the infrastructure project"
  type        = string
  default     = "selva-terraform"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "development"
}

variable "vpc_cidr" {
  description = "CIDR block for the SELVA VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "instance_type" {
  description = "EC2 instance type for the web servers"
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum number of web servers"
  type        = number
  default     = 2
}

variable "desired_capacity" {
  description = "Desired number of web servers"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of web servers"
  type        = number
  default     = 4
}
