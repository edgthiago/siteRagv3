FROM php:8.2-apache
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl libpng-dev libjpeg-dev libfreetype6-dev libxml2-dev libonig-dev mariadb-client \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install pdo_mysql mysqli gd mbstring xml \
    && a2enmod rewrite && rm -rf /var/lib/apt/lists/*
# FluxCP + SQL do rAthena (apenas desenvolvimento). Baixa por curl (sem git).
RUN rm -rf /var/www/html && mkdir -p /var/www/html /opt/rathena/sql-files \
    && curl -fsSL https://github.com/rathena/FluxCP/archive/refs/heads/master.tar.gz | tar xz --strip-components=1 -C /var/www/html \
    && for f in main logs item_db item_db_re item_db2 item_db2_re item_db_equip item_db_etc item_db_usable item_db_re_equip item_db_re_etc item_db_re_usable mob_db mob_db_re mob_db2 mob_db2_re mob_skill_db mob_skill_db_re mob_skill_db2 mob_skill_db2_re; do \
         curl -fsSL -o /opt/rathena/sql-files/$f.sql https://raw.githubusercontent.com/rathena/rathena/master/sql-files/$f.sql || exit 1; \
       done
# Não mostrar avisos/deprecações do PHP na tela (o FluxCP gera algumas no PHP 8.x).
RUN printf 'display_errors=Off\nlog_errors=On\nerror_reporting=E_ALL & ~E_DEPRECATED & ~E_NOTICE\n' > /usr/local/etc/php/conf.d/zz-flux.ini
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
CMD ["apache2-foreground"]
