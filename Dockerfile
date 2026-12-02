FROM php:8.3-fpm-alpine AS base

RUN apk add --no-cache \
    nginx \
    sqlite \
    sqlite-dev \
    && docker-php-ext-install pdo pdo_sqlite opcache

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

# --- deps stage ---
FROM base AS deps

COPY composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --prefer-dist

# --- build stage ---
FROM base AS build

COPY . .
COPY --from=deps /var/www/html/vendor vendor/

RUN composer dump-autoload --optimize \
    && php artisan config:cache \
    && php artisan route:cache \
    && php artisan view:cache \
    && chown -R www-data:www-data storage bootstrap/cache

# --- production stage ---
FROM build AS production

COPY docker/nginx.conf /etc/nginx/nginx.conf
COPY docker/start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 8080

CMD ["/start.sh"]
