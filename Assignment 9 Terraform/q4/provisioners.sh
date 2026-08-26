#!/bin/bash
# Update package list and install Nginx
sudo apt-get update -y
sudo apt-get install nginx -y

# Start and enable Nginx service
sudo systemctl start nginx
sudo systemctl enable nginx

# Create a test HTML page
echo "<h1>Welcome to Nginx Webserver configured via Terraform!</h1>" | sudo tee /var/www/html/index.html
