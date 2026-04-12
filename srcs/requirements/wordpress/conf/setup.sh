#!/bin/bash
set -e

mkdir -p /var/www/html
cd /var/www/html

WP_ADMIN_PASSWORD=$(sed -n '1p' /run/secrets/credentials)
WP_USER_PASSWORD=$(sed -n '2p' /run/secrets/credentials)

if [ ! -f wp-config.php ]; then

    wp core download --allow-root --force

    echo "Waiting for MariaDB..."
    until mysqladmin ping -h mariadb -u ${MYSQL_USER} -p$(cat /run/secrets/db_password) --silent 2>/dev/null; do
        sleep 2
    done
    echo "MariaDB ready."

    wp config create --allow-root \
        --dbname=${MYSQL_DATABASE} \
        --dbuser=${MYSQL_USER} \
        --dbpass=$(cat /run/secrets/db_password) \
        --dbhost=mariadb:3306 \
        --skip-check

    wp config set --allow-root FORCE_SSL_ADMIN true --raw
    wp config set --allow-root FORCE_SSL_LOGIN true --raw

    wp core install --allow-root \
        --url=https://${DOMAIN_NAME} \
        --title="Inception" \
        --admin_user=${WP_ADMIN_USER} \
        --admin_password=${WP_ADMIN_PASSWORD} \
        --admin_email=${WP_ADMIN_EMAIL}

    wp user create --allow-root \
        ${WP_USER} ${WP_USER_EMAIL} \
        --user_pass=${WP_USER_PASSWORD} \
        --role=author

    chown -R www-data:www-data /var/www/html
fi

sed -i 's|listen = /run/php/php7.4-fpm.sock|listen = 9000|' /etc/php/7.4/fpm/pool.d/www.conf
mkdir -p /run/php
exec php-fpm7.4 -F