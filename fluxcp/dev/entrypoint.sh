#!/bin/bash
set -e
cd /var/www/html
DB="mariadb --skip-ssl -h db -uragnarok -pragnarok ragnarok"
until ERR=$($DB -e 'select 1' 2>&1 >/dev/null); do echo "Aguardando banco... ${ERR}"; sleep 3; done
if [ -z "$($DB -N -e "show tables like 'login'")" ]; then
  echo "Importando SQL do rAthena..."
  $DB < /opt/rathena/sql-files/main.sql
  $DB < /opt/rathena/sql-files/logs.sql
  for f in /opt/rathena/sql-files/item_db*.sql /opt/rathena/sql-files/mob_db*.sql /opt/rathena/sql-files/mob_skill_db*.sql; do $DB < "$f"; done
fi
# Configuração (só na primeira vez)
if [ ! -f config/.dev-configured ]; then
  sed -i "s/'ServerAddress'\(\s*\)=> '[^']*'/'ServerAddress'\1=> '${SERVER_ADDRESS:-localhost:8081}'/; s/'BaseURI'\(\s*\)=> '[^']*'/'BaseURI'\1=> ''/; s/'ForceHTTPS'\(\s*\)=> true/'ForceHTTPS'\1=> ${FORCE_HTTPS:-false}/; s/'InstallerPassword'\(\s*\)=> '[^']*'/'InstallerPassword'\1=> 'dev'/; s/'ThemeName'\(\s*\)=> array([^)]*)/'ThemeName'\1=> array('ragnaverse', 'default')/; s/'DefaultLanguage'\(\s*\)=> '[^']*'/'DefaultLanguage'\1=> 'pt_br'/; s/'SiteTitle'\(\s*\)=> '[^']*'/'SiteTitle'\1=> 'RagnaVerse'/" config/application.php
  sed -i "s/'Hostname'\(\s*\)=> '127.0.0.1'/'Hostname'\1=> 'db'/" config/servers.php
  touch config/.dev-configured
fi
chown -R www-data:www-data data config 2>/dev/null || true
exec docker-php-entrypoint "$@"
