#!/bin/bash
set -e

echo "=== Updating system packages ==="
sudo dnf update -y

echo "=== Installing Nginx, Git, and Certbot ==="
sudo dnf install -y nginx git certbot python3-certbot-nginx

echo "=== Setting up website directory ==="
sudo mkdir -p /var/www/virusinferno
sudo chown -R nginx:nginx /var/www/virusinferno
sudo chmod -R 755 /var/www/virusinferno

echo "=== Cloning website from GitHub ==="
# Clean old files before cloning
sudo rm -rf /var/www/virusinferno/*
sudo git clone https://github.com/virusinferno911/virusinferno-website.git /var/www/virusinferno

echo "=== Configuring Nginx ==="
sudo tee /etc/nginx/conf.d/virusinferno.conf > /dev/null <<EOL
server {
    listen 80;
    server_name virusinferno.xyz www.virusinferno.xyz;

    root /var/www/virusinferno;
    index index.html;

    location / {
        try_files \$uri \$uri/ =404;
    }
}
EOL

echo "=== Testing and reloading Nginx ==="
sudo nginx -t
sudo systemctl enable nginx
sudo systemctl restart nginx

echo "=== Obtaining SSL certificate with Certbot ==="
sudo certbot --nginx -d virusinferno.xyz -d www.virusinferno.xyz --non-interactive --agree-tos -m your-email@example.com

echo "=== Setup Complete! ==="
