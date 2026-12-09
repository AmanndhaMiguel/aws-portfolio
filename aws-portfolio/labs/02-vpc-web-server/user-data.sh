#!/bin/bash
dnf install -y httpd php php-fpm php-mysqli mariadb105 wget unzip
wget https://aws-tc-largeobjects.s3.us-west-2.amazonaws.com/CUR-TF-100-RESTRT-1/267-lab-NF-build-vpc-web-server/s3/lab-app.zip -O /tmp/lab-app.zip
unzip -o /tmp/lab-app.zip -d /var/www/html/
systemctl enable --now php-fpm
systemctl enable --now httpd
