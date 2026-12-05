#!/bin/bash

set -euo pipefail

# Install Nginx on Amazon Linux 2023.
dnf update -y
dnf install -y nginx curl

# Fetch an IMDSv2 token before requesting instance metadata.
TOKEN=$(curl -sS -X PUT \
  "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

# Retrieve instance details from the EC2 metadata service.
INSTANCE_ID=$(curl -sS \
  -H "X-aws-ec2-metadata-token: $${TOKEN}" \
  "http://169.254.169.254/latest/meta-data/instance-id")

AZ=$(curl -sS \
  -H "X-aws-ec2-metadata-token: $${TOKEN}" \
  "http://169.254.169.254/latest/meta-data/placement/availability-zone")

HOSTNAME=$(hostname)

# Create a simple page that identifies the responding application server.
cat > /usr/share/nginx/html/index.html <<HTML
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${APP_NAME} - Application Server</title>
  <style>
    body {
      font-family: Arial, sans-serif;
      background: #f3f4f6;
      padding: 40px;
    }
    .container {
      max-width: 650px;
      margin: auto;
      background: white;
      padding: 30px;
      border-radius: 12px;
    }
    h1 { color: #2563eb; }
    .info { padding: 10px 0; border-bottom: 1px solid #eee; }
  </style>
</head>
<body>
  <div class="container">
    <h1>${APP_NAME}</h1>
    <h2>Application Server is Running</h2>
    <div class="info"><strong>Hostname:</strong> $${HOSTNAME}</div>
    <div class="info"><strong>Instance ID:</strong> $${INSTANCE_ID}</div>
    <div class="info"><strong>Availability Zone:</strong> $${AZ}</div>
  </div>
</body>
</html>
HTML

# Enable and start Nginx.
systemctl enable nginx
systemctl start nginx
