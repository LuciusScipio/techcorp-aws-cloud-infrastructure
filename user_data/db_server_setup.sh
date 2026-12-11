#!/bin/bash
yum update -y
amazon-linux-extras install postgresql14 -y
yum install -y postgresql-server
postgresql-setup initdb
systemctl start postgresql
systemctl enable postgresql

# Fetch secret from AWS Secrets Manager
SECRET_NAME="techcorp/webserver/credentials"
SECRET_JSON=$(aws secretsmanager get-secret-value \
  --secret-id "$SECRET_NAME" \
  --region "$REGION" \
  --query SecretString \
  --output text)

# Extract the password using jq
EC2_USER_PASSWORD=$(echo "$SECRET_JSON" | jq -r '.EC2_USER_PASSWORD')

# Configure password authentication safely
if [ -n "$EC2_USER_PASSWORD" ] && [ "$EC2_USER_PASSWORD" != "null" ]; then
    echo "ec2-user:${EC2_USER_PASSWORD}" | chpasswd
    sed -i 's/^#*PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
    systemctl restart sshd
else
    echo "Failed to retrieve EC2_USER_PASSWORD from Secrets Manager" >&2
    exit 1
fi

# Clear sensitive variables from memory
unset SECRET_JSON EC2_USER_PASSWORD
