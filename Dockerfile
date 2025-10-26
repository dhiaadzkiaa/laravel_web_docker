FROM php:8.1-apache

# Install system deps
RUN apt-get update && apt-get install -y         git         unzip         libonig-dev         libzip-dev         zip         curl         && docker-php-ext-install pdo_mysql mbstring zip

# Install composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

# Create project using composer (only when building image)
# If . (current dir) already contains a Laravel project, composer will skip.
RUN if [ ! -f artisan ]; then composer create-project --prefer-dist laravel/laravel .; fi

# Add a simple users route and controller file (to make a test page)
COPY docker/after_create_app.sh /usr/local/bin/after_create_app.sh
RUN chmod +x /usr/local/bin/after_create_app.sh && /usr/local/bin/after_create_app.sh

# Enable Apache mod_rewrite
RUN a2enmod rewrite

# Set permissions
RUN chown -R www-data:www-data /var/www/html && chmod -R 755 /var/www/html/storage /var/www/html/bootstrap/cache

EXPOSE 80

CMD ["apache2-foreground"]