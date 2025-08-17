#!/bin/bash
# PATENGABD Auto Deploy Script

DOMAIN="patengabd.com"   # আপনার ডোমেইন দিন
EMAIL="youremail@gmail.com"  # SSL এর জন্য ইমেইল দিন

echo "=============================="
echo " PATENGABD Deployment Started "
echo "=============================="

# Update packages
apt update && apt upgrade -y

# Install Docker & dependencies
apt install -y docker.io docker-compose git curl ufw nginx certbot python3-certbot-nginx

# Enable firewall
ufw allow OpenSSH
ufw allow 'Nginx Full'
ufw --force enable

# Start Docker services
docker compose up -d

# Configure Nginx Reverse Proxy
cat > /etc/nginx/sites-available/patengabd <<EOL
server {
    listen 80;
    server_name $DOMAIN www.$DOMAIN;

    location / {
        proxy_pass http://localhost:5173;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOL

ln -s /etc/nginx/sites-available/patengabd /etc/nginx/sites-enabled/
nginx -t && systemctl restart nginx

# Install SSL Certificate
certbot --nginx -d $DOMAIN -d www.$DOMAIN --non-interactive --agree-tos -m $EMAIL

echo "=============================="
echo " PATENGABD Deployment Finished "
echo " Visit: https://$DOMAIN "
echo "=============================="
