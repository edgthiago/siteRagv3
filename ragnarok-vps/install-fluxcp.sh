#!/usr/bin/env bash
# Instala o FluxCP (painel web do rAthena) com nginx + PHP-FPM no Ubuntu 24.04.
# Rode como root DEPOIS do install-rathena.sh:  bash install-fluxcp.sh
set -euo pipefail

PUBLIC_IP="${PUBLIC_IP:-189.24.30.78}"
# Cookie de sessao do FluxCP nao funciona com IP no dominio: use um nome de host
SITE_HOST="${SITE_HOST:-srv2216329.hstgr.cloud}"
SITE_DIR=/var/www/fluxcp
CRED=/root/rathena-credentials.txt

[ "$(id -u)" -eq 0 ] || { echo "Rode como root"; exit 1; }
[ -f "$CRED" ] || { echo "Falta $CRED. Rode antes o install-rathena.sh"; exit 1; }
# shellcheck disable=SC1090
. "$CRED"

echo "==> Pacotes"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y nginx git openssl php-fpm php-mysql php-gd php-mbstring php-xml php-curl php-zip

PHPV=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')
SOCK=/run/php/php${PHPV}-fpm.sock
echo "date.timezone = America/Sao_Paulo" > /etc/php/$PHPV/fpm/conf.d/99-flux.ini
systemctl enable --now php${PHPV}-fpm

echo "==> FluxCP"
if [ ! -d "$SITE_DIR/.git" ]; then
  git clone --depth 1 https://github.com/rathena/FluxCP.git "$SITE_DIR"
fi
mkdir -p "$SITE_DIR/data/logs" "$SITE_DIR/data/itemshop" "$SITE_DIR/data/tmp"

if [ ! -f /root/fluxcp-installer-password.txt ]; then
  umask 077
  openssl rand -hex 6 > /root/fluxcp-installer-password.txt
fi
INST_PASS=$(cat /root/fluxcp-installer-password.txt)

echo "==> Configuracao"
# application.php
perl -0pi -e "s/('ServerAddress'\s*=>\s*)'[^']*'/\$1'$SITE_HOST'/; s/('BaseURI'\s*=>\s*)'[^']*'/\$1''/; s/('InstallerPassword'\s*=>\s*)'[^']*'/\$1'$INST_PASS'/" "$SITE_DIR/config/application.php"
# servers.php: usuario/senha/banco do rAthena (3 blocos: DbConfig, LogsDbConfig, WebDbConfig)
perl -0pi -e "s/('Username'\s*=>\s*)'[^']*'/\$1'$DB_USER'/g; s/('Password'\s*=>\s*)'[^']*'/\$1'$DB_PASS'/g; s/('Database'\s*=>\s*)'[^']*'/\$1'$DB_NAME'/g" "$SITE_DIR/config/servers.php"

chown -R www-data:www-data "$SITE_DIR/data"
chmod -R u+rwX "$SITE_DIR/data"

echo "==> nginx"
cat > /etc/nginx/sites-available/fluxcp <<EOF
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;
    root $SITE_DIR;
    index index.php;

    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }
    location ~ \.php\$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:$SOCK;
    }
    location ~ /\.(?!well-known) { deny all; }
    location ~ ^/(config|lib|modules|addons|lang)/ { deny all; }
    location ~ ^/data/(logs|tmp|itemshop)/ { deny all; }
}
EOF
ln -sf /etc/nginx/sites-available/fluxcp /etc/nginx/sites-enabled/fluxcp
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl enable nginx
systemctl restart nginx

echo
echo "Pronto. Abra:  http://$SITE_HOST/"
echo "Senha do instalador do FluxCP (guardada em /root/fluxcp-installer-password.txt): $INST_PASS"
echo "Na primeira visita, o FluxCP pede essa senha para criar as tabelas dele."
