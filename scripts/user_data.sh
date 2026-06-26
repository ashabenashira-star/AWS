#!/bin/bash
sudo apt update -y
sudo apt install nginx -y
sudo rm -f /var/www/html/index.nginx-debian.html
echo "Hello world from external file!" | sudo tee /var/www/html/index.html
sudo systemctl restart nginx
