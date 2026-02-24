#!/bin/bash
exec > /var/log/user-data.log 2>&1

# ---------------------------
# VARIABLES
# ---------------------------
DB_NAME="${db_name}"
DB_USER="${db_user}"
DB_PASSWORD="${db_password}"
DB_HOST="${db_host}"

# ---------------------------
# SYSTEM UPDATE
# ---------------------------

dnf update -y
dnf install -y wget tar httpd php php-mysqlnd php-xml php-mbstring php-json php-cli php-curl mariadb105

systemctl enable httpd
systemctl start httpd

# Download and install WordPress
cd /tmp || exit
wget https://wordpress.org/latest.tar.gz
tar -xzf latest.tar.gz
rm -rf /var/www/html/*
mv wordpress/* /var/www/html/
chown -R apache:apache /var/www/html
chmod -R 755 /var/www/html