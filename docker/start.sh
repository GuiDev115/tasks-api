#!/bin/sh
set -e

cd /var/www/html

touch database/database.sqlite
chown www-data:www-data database/database.sqlite

php artisan migrate --force

php-fpm -D
nginx -g "daemon off;"
