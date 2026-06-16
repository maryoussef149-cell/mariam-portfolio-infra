locals {
  env = terraform.workspace  # "dev" or "prod"
}

# ---------- VPC ----------
resource "aws_vpc" "main" {
  cidr_block           = local.env == "prod" ? "10.1.0.0/16" : "10.0.0.0/16"
  enable_dns_hostnames = true
  tags = { Name = "${local.env}-mariam-vpc" }
}

# ---------- Subnet ----------
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = local.env == "prod" ? "10.1.1.0/24" : "10.0.1.0/24"
  map_public_ip_on_launch = true
  tags = { Name = "${local.env}-public-subnet" }
}

# ---------- Internet Gateway ----------
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "${local.env}-igw" }
}

# ---------- Route Table ----------
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "${local.env}-rt" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# ---------- Security Group ----------
resource "aws_security_group" "portfolio_sg" {
  name   = "${local.env}-portfolio-sg"
  vpc_id = aws_vpc.main.id

  # Allow HTTP 
  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow SSH 
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${local.env}-sg" }
}

# ---------- EC2 ----------
resource "aws_instance" "portfolio" {
  ami                    = "ami-0c02fb55956c7d316"  # Amazon Linux 2, us-east-1
  instance_type          = local.env == "prod" ? "t3.small" : "t3.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.portfolio_sg.id]
  key_name               = var.key_pair_name

  
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y docker git
    service docker start
    usermod -a -G docker ec2-user
    git clone https://github.com/maryoussef149-cell/mariam-portfolio.git /home/ec2-user/app
    cd /home/ec2-user/app
    docker build -t mariam-portfolio .
    docker run -d -p 80:80 --name portfolio mariam-portfolio
  EOF

  tags = { Name = "${local.env}-mariam-portfolio" }
}

# ---------- S3 ----------
resource "aws_s3_bucket" "portfolio_assets" {
  bucket = "${local.env}-mariam-portfolio-assets"
  tags   = { Environment = local.env }
}

resource "aws_s3_bucket_versioning" "assets_versioning" {
  bucket = aws_s3_bucket.portfolio_assets.id
  versioning_configuration {
    status = "Enabled"
  }
}