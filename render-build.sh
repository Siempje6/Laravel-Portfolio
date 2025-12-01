#!/usr/bin/env bash
set -e

echo "Running composer..."
composer install --no-dev --optimize-autoloader --no-interaction

echo "NPM install & build..."
npm ci
npm run build

echo "Clearing caches..."
php artisan optimize:clear || true

echo "Caching config & routes..."
php artisan config:cache || true
php artisan route:cache || true

echo "Create storage link..."
php artisan storage:link || true

echo "Running migrations..."
php artisan migrate --force --isolated || true

echo "Build step finished."
