# VPC Resource
resource "aws_vpc" "demo" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true

  tags = {
    Name = "${var.environment}-vpc"
  }
}

# PUBLIC SUBNET
resource "aws_subnet" "demo" {
  for_each                = toset(var.availability_zone)
  vpc_id                  = aws_vpc.demo.id
  cidr_block              = cidrsubnet(aws_vpc.demo.cidr_block, 8, index(var.availability_zone, each.value))
  availability_zone       = each.value
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.environment}-subnet-${each.value}"
  }
}

# internet gateway
resource "aws_internet_gateway" "demo" {
  vpc_id = aws_vpc.demo.id

  tags = {
    Name = "${var.environment}-igw"
  }
}

# route table
resource "aws_route_table" "demo" {
  vpc_id = aws_vpc.demo.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.demo.id
  }

  tags = {
    Name = "${var.environment}-rt"
  }
}

# ROUTE TABLE ASSOCIATION
resource "aws_route_table_association" "demo" {
  for_each       = aws_subnet.demo
  subnet_id      = each.value.id
  route_table_id = aws_route_table.demo.id
}

# ALB security group
resource "aws_security_group" "demo_alb" {
  name   = "${var.environment}-alb-sg"
  vpc_id = aws_vpc.demo.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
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
    Name = "${var.environment}-alb-sg"
  }
}

# Security Group for EC2
resource "aws_security_group" "demo" {
  name   = "${var.environment}-sg"
  vpc_id = aws_vpc.demo.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.demo_alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.environment}-ec2-sg"
  }
}

# launch template
resource "aws_launch_template" "demo" {
  name                   = "${var.environment}-launch-template"
  instance_type          = var.instance_type
  image_id               = var.ami_id
  vpc_security_group_ids = [aws_security_group.demo.id]
  key_name               = var.key_name

  user_data = filebase64("${path.module}/scripts/userdata.sh")

  tags = {
    Name = "${var.environment}-template"
  }
}

# ALB
resource "aws_lb" "demo" {
  name               = "${var.environment}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.demo_alb.id]
  subnets            = [for subnet in aws_subnet.demo : subnet.id]

  tags = {
    Name = "${var.environment}-alb"
  }
}

# Target Groups
resource "aws_lb_target_group" "demo" {
  name        = "${var.environment}-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = aws_vpc.demo.id
  target_type = "instance"

  health_check {
    path                = "/"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }

  tags = {
    Name = "${var.environment}-tg"
  }
}

# LISTENER
resource "aws_lb_listener" "demo" {
  load_balancer_arn = aws_lb.demo.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.demo.arn
  }
}

# AUTO SCALING GROUP
resource "aws_autoscaling_group" "demo" {
  name                      = "${var.environment}-asg"
  desired_capacity          = var.asg_desired_capacity
  max_size                  = var.asg_max_size
  min_size                  = var.asg_min_size
  vpc_zone_identifier       = [for subnet in aws_subnet.demo : subnet.id]
  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.demo.id
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.demo.arn]
}
