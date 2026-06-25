resource "aws_vpc" "my_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true 
  enable_dns_hostnames = true

  tags = {
    Name = "my-custom-vpc"
  }
}

resource "aws_internet_gateway" "my_internet_gateway" {
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Name = "my-internet-gateway"
  }
}

resource "aws_subnet" "my_subnet" {
  for_each = var.subnet_matrix

  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.value.availability_zone
  map_public_ip_on_launch = each.value.is_public
  
  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "subnet-${each.key}"
  }
}

resource "aws_route_table" "my_route_table" {
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Name = "my-public-route-table"
  }
}

resource "aws_route" "my_route" {
  route_table_id         = aws_route_table.my_route_table.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.my_internet_gateway.id 
}

resource "aws_route_table_association" "public_assoc" {
  for_each = { for k, v in var.subnet_matrix : k => v if v.is_public == true }

  subnet_id      = aws_subnet.my_subnet[each.key].id
  route_table_id = aws_route_table.my_route_table.id
}

resource "aws_security_group" "my_security_group" {
  name        = "my-security-group"
  description = "Allow SSH and HTTP access"
  vpc_id      = aws_vpc.my_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = {
    Name = "my-security-group"
  } 
}

resource "aws_instance" "my_instance" {
  for_each = var.instance_matrix

  ami                    = each.value.ami
  instance_type          = each.value.instance_type
  subnet_id              = aws_subnet.my_subnet[each.value.target_subnet].id
  vpc_security_group_ids = [aws_security_group.my_security_group.id]
  
  
  user_data_replace_on_change = true

  user_data = <<-EOF
              #!/bin/bash
              apt-get update
              apt-get install -y apache2
              systemctl start apache2 
              systemctl enable apache2
              echo "Hello, World from EC2!" > /var/www/html/index.html
              EOF

  tags = {
    Name = "instance-${each.key}"
  }
}
