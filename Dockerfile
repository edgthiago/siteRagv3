# RagnaVerse - Deploy Production Ready

FROM php:8.2-apache

# Instalar extensões PHP necessárias
RUN apt-get update && apt-get install -y \
    libzip-dev \
    zip \
    unzip \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    && docker-php-ext-install pdo_mysql mysqli zip gd mbstring xml

# Habilitar módulos Apache
RUN a2enmod rewrite headers expires remoteip

# Configurar Apache para produção
COPY apache-config.conf /etc/apache2/sites-available/000-default.conf

# Copiar arquivos do site
COPY . /var/www/html/

# Configurar permissões
RUN chown -R www-data:www-data /var/www/html/ \
    && chmod -R 755 /var/www/html/ \
    && find /var/www/html/config -type f -exec chmod 640 {} ;

# Otimizar para produção
RUN echo "opcache.enable=1" >> /usr/local/etc/php/conf.d/docker-php-opcache.ini \
    && echo "opcache.memory_consumption=256" >> /usr/local/etc/php/conf.d/docker-php-opcache.ini \
    && echo "opcache.max_accelerated_files=20000" >> /usr/local/etc/php/conf.d/docker-php-opcache.ini

# Configurar timezone
RUN echo "date.timezone=America/Sao_Paulo" >> /usr/local/etc/php/conf.d/timezone.ini

EXPOSE 80 443

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost/api/?endpoint=status || exit 1

CMD ["apache2-foreground"]
