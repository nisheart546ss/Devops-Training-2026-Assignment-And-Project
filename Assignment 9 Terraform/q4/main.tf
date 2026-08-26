provider "aws" {
  region = "us-east-1" # Ensure this matches your AMI region
}

# 1. Security Group to allow HTTP (Port 80) and outbound traffic
resource "aws_security_group" "nginx_sg" {
  name        = "nginx-server-sg"
  description = "Allow HTTP traffic"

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
}

# 2. EC2 Instance passing provisioners.sh via user_data
resource "aws_instance" "nginx_server" {
  ami                    = "ami-0355fe804a20b1627" # Replace with your AMI ID if different
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.nginx_sg.id]

  # Pass the shell script using the file() function
  user_data = file("${path.module}/provisioners.sh")

  tags = {
    Name = "Nginx-Webserver"
  }
}

# Output the public IP so you can test it easily
output "server_public_ip" {
  value       = aws_instance.nginx_server.public_ip
  description = "Public IP address of the Nginx server"
}
