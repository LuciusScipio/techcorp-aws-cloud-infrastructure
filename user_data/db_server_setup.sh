#!/bin/bash
yum update -y
amazon-linux-extras install postgresql14 -y
yum install -y postgresql-server
postgresql-setup initdb
systemctl start postgresql
systemctl enable postgresql

# Setup user for password access
echo "ec2-user:TechCorp2026!" | chpasswd
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd