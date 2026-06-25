variable "vpc_cidr" {
    type = string
    default = "10.0.0.0/16"
    description = "The CIDR block for the VPC"
    validation {
        condition     = can(cidrsubnet(var.vpc_cidr, 8, 0))
        error_message = "The provided VPC CIDR block is not valid."
    }
}
variable "subnet_matrix" {
    type = map(object({
        cidr_block = string
        availability_zone = string
        is_public = bool
    }))
    default = {
        "subnet1" = {
            cidr_block = "10.0.1.0/24"
            availability_zone = "ap-south-1a"
            is_public = true
        }
        "subnet2" = {
            cidr_block = "10.0.2.0/24"
            availability_zone = "ap-south-1b"
            is_public = false
        }
    }
}
variable "instance_matrix" {
    type = map(object({
        ami = string
        instance_type = string
        target_subnet = string
    }))
    default = {
        "instance1" = {
            ami = "ami-0bc7aabcf58d1e02a"
            instance_type = "t3.micro"
            target_subnet = "subnet1"
        }
        "instance2" = {
            ami = "ami-0bc7aabcf58d1e02a"
            instance_type = "t3.micro"
            target_subnet = "subnet2"
        }
    }
}