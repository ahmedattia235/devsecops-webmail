FROM php:8.2-apache
RUN apt-get update && apt-get install -y libzip-dev libicu-dev libpng-dev libjpeg-dev libfreetype6-dev \
    && docker-php-ext-install intl zip exif gd \
    && a2enmod rewrite \
    && sed -i 's/AllowOverride None/AllowOverride All/' /etc/apache2/apache2.conf \
    && rm -rf /var/lib/apt/lists/*
COPY roundcubemail/ /var/www/html/
COPY config/config.inc.php /var/www/html/config/config.inc.php
RUN mkdir -p /var/www/html/db && chown -R www-data:www-data /var/www/html/db /var/www/html/logs /var/www/html/temp
RUN echo "expose_php=Off" > /usr/local/etc/php/conf.d/hardening.ini \
    && a2enmod headers \
    && printf 'ServerTokens Prod\nServerSignature Off\nHeader always set X-Content-Type-Options "nosniff"\nHeader always set X-Frame-Options "SAMEORIGIN"\nHeader always set Referrer-Policy "same-origin"\nHeader always set Permissions-Policy "geolocation=(), camera=(), microphone=()"\n' > /etc/apache2/conf-available/security-headers.conf \
    && a2enconf security-headers
RUN rm -rf /var/www/html/installer
