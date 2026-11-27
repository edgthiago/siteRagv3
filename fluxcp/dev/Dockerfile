FROM php:8.2-apache
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates git libpng-dev libjpeg-dev libfreetype6-dev libxml2-dev libonig-dev mariadb-client \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install pdo_mysql mysqli gd mbstring xml \
    && a2enmod rewrite && rm -rf /var/lib/apt/lists/*
# FluxCP + SQL do rAthena (apenas desenvolvimento)
RUN rm -rf /var/www/html && git clone --depth 1 https://github.com/rathena/FluxCP.git /var/www/html \
    && git clone --depth 1 --filter=blob:none --sparse https://github.com/rathena/rathena.git /opt/rathena \
    && git -C /opt/rathena sparse-checkout set sql-files
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
CMD ["apache2-foreground"]
