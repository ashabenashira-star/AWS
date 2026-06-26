variable "aws_region" {
  type        = string
  default     = "ap-south-1"
  description = "AWS Region code"
}

variable "availability_zone" {
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
  description = "List of target availability zones"
}

variable "vpc_cidr" {
  type        = string
  default     = "10.0.0.0/16"
  description = "CIDR block for the VPC"
}

variable "environment" {
  type        = string
  default     = "demo"
  description = "Environment name used for naming resources"
}

variable "instance_type" {
  type        = string
  default     = "t3.micro"
  description = "EC2 instance type for the launch template"
}

variable "ami_id" {
  type        = string
  default     = "ami-0f58b397bc5c1f2e8"
  description = "Ubuntu AMI ID for the EC2 instances"
}

variable "key_name" {
  type        = string
  default     = "my-ec2-key"
  description = "SSH key pair name for EC2 access"
}

variable "asg_min_size" {
  type        = number
  default     = 1
  description = "Minimum number of instances in ASG"
}

variable "asg_max_size" {
  type        = number
  default     = 3
  description = "Maximum number of instances in ASG"
}

variable "asg_desired_capacity" {
  type        = number
  default     = 2
  description = "Desired number of instances in ASG"
}
