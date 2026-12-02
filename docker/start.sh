#!/bin/sh
set -e

cd /var/www/html

mkdir -p storage/database
touch storage/database/database.sqlite

php artisan config:cache
php artisan route:cache
php artisan view:cache
php artisan migrate --force

chown -R www-data:www-data storage bootstrap/cache

php-fpm -D
nginx -g "daemon off;"
