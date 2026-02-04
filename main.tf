provider "aws" {
  region = "us-east-1"
}

# Create key pair
resource "aws_key_pair" "abin_key" {
  key_name   = "abin-key"
  public_key = file("~/.ssh/abin-key.pub")
}

# Security Group
resource "aws_security_group" "strapi_sg" {
  name        = "strapi-sg"
  description = "Allow SSH and HTTP"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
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
}

# EC2 Instance
resource "aws_instance" "strapi_ec2" {
  ami                    = "ami-0fc5d935ebf8bc3bc" # Ubuntu 22.04 (us-east-1)
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.abin_key.key_name
  vpc_security_group_ids = [aws_security_group.strapi_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    apt update -y
    apt upgrade -y

    # Install Node.js 18
    curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
    apt install -y nodejs

    # Install build tools
    apt install -y build-essential

    # Install PM2
    npm install -g pm2

    # Create Strapi app
    npx create-strapi-app@latest strapi-app --quickstart

    # Start Strapi with PM2
    cd strapi-app
    pm2 start npm --name "strapi" -- run develop
    pm2 startup
    pm2 save
  EOF

  tags = {
    Name = "Strapi-EC2-Abin"
  }
}