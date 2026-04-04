#!/bin/bash

sleep 60
# Update and install Apache
yum update -y
yum install -y httpd
systemctl start httpd
systemctl enable httpd

# Get instance ID for the index page
INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)


# Create a HTML page
echo "<h1>Welcome to TechCorp - Web Server</h1><p>Connectivity Verified via Application Load Balancer</p><p>Instance ID: $INSTANCE_ID</p>" > /var/www/html/index.html


# Setup user for password access
echo "ec2-user:TechCorp2026!" | chpasswd
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd