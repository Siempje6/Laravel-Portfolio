# Stage 1: build frontend assets
FROM node:20 AS node_builder
WORKDIR /app
COPY package*.json ./         # package.json + package-lock.json
RUN npm install               # <- verander hier van 'npm ci' naar 'npm install'
COPY . .
RUN npm run build

# Stage 2: php + composer
FROM php:8.2-fpm AS php_base
WORKDIR /var/www/html
RUN apt-get update && apt-get install -y \
    git zip unzip libzip-dev libonig-dev libpng-dev libicu-dev libpq-dev \
    && docker-php-ext-install pdo pdo_pgsql zip intl gd

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

COPY . .
RUN composer install --no-dev --optimize-autoloader

COPY --from=node_builder /app/public/build ./public/build

RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

EXPOSE 10000

CMD ["php", "-S", "0.0.0.0:10000", "-t", "public"]
