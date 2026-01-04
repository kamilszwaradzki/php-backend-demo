#!/bin/bash
set -e

# Copy .env if it doesn't exist
if [ ! -f .env ]; then
    echo "Creating .env file..."
    cp .env.example .env
    
    # Configure SQLite by default
    sed -i 's/DB_CONNECTION=mysql/DB_CONNECTION=sqlite/' .env
    sed -i 's|# DB_DATABASE=/var/www/html/database/database.sqlite|DB_DATABASE=/var/www/html/database/database.sqlite|' .env
    sed -i '/^DB_HOST=/d' .env
    sed -i '/^DB_PORT=/d' .env
    sed -i '/^DB_USERNAME=/d' .env
    sed -i '/^DB_PASSWORD=/d' .env
fi

# Create SQLite database if using SQLite
if grep -q "DB_CONNECTION=sqlite" .env; then
    echo "Setting up SQLite database..."
    mkdir -p database
    chgrp -R www-data database
    chmod 775 database
    touch database/database.sqlite
    chmod 664 database/database.sqlite
fi

# Generate application key if not set
if ! grep -q "APP_KEY=base64:" .env; then
    echo "Generating application key..."
    php artisan key:generate
fi

# Run migrations
echo "Running migrations..."
php artisan migrate --force

# Clear and cache config
echo "Optimizing application..."
php artisan config:cache
php artisan route:cache

# Set proper permissions
echo "Setting proper permissions for www-data..."
chown -R www-data:www-data storage bootstrap/cache database
chmod -R 775 storage bootstrap/cache database

echo "Laravel application is ready!"

# Execute CMD
exec "$@"