# Stage 1: build frontend assets
FROM node:20 AS node_builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

# Stage 2: php + composer
FROM php:8.2-fpm AS php_base
WORKDIR /var/www/html
# dependencies
RUN apt-get update && apt-get install -y \
    git zip unzip libzip-dev libonig-dev libpng-dev libicu-dev libpq-dev \
    && docker-php-ext-install pdo pdo_pgsql zip intl gd

# install composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# copy app
COPY . .
# install php deps
RUN composer install --no-dev --optimize-autoloader

# copy built assets
COPY --from=node_builder /app/public/build ./public/build

# permissions
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

# Expose port (Render routes to container)
EXPOSE 10000

# Use a simple builtin server for container CMD, or use php-fpm + nginx in image.
CMD ["php", "-S", "0.0.0.0:10000", "-t", "public"]
