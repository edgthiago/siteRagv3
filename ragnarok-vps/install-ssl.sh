#!/usr/bin/env bash
# Ativa HTTPS (Let's Encrypt) para o dominio e ajusta FluxCP/API para usa-lo.
# Rode como root DEPOIS de install-site.sh, com o DNS do dominio ja apontando para a VPS.
set -euo pipefail

DOMAIN="${DOMAIN:-ragnaverse.tech}"
FLUX_DIR=/var/www/fluxcp
CONF=/etc/nginx/sites-available/ragnaverse

[ "$(id -u)" -eq 0 ] || { echo "Rode como root"; exit 1; }
[ -f "$CONF" ] || { echo "Falta $CONF (rode install-site.sh)"; exit 1; }

echo "==> Conferindo DNS"
IP_VPS=$(curl -4fsS https://api.ipify.org || true)
IP_DNS=$(getent ahostsv4 "$DOMAIN" | awk '{print $1; exit}' || true)
echo "VPS: ${IP_VPS:-?}  |  $DOMAIN aponta para: ${IP_DNS:-?}"
if [ -n "$IP_VPS" ] && [ "$IP_VPS" != "$IP_DNS" ]; then
  echo "O DNS ainda nao aponta para esta VPS. Aguarde alguns minutos e rode de novo."; exit 1
fi

echo "==> Pacotes"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y certbot python3-certbot-nginx

echo "==> nginx: server_name"
sed -i "s/server_name .*;/server_name $DOMAIN www.$DOMAIN;/" "$CONF"
nginx -t
systemctl reload nginx

echo "==> Certificado HTTPS"
certbot --nginx -d "$DOMAIN" -d "www.$DOMAIN" --redirect --agree-tos \
  --register-unsafely-without-email --non-interactive

echo "==> FluxCP e API usam o dominio"
perl -0pi -e "s/('ServerAddress'\s*=>\s*)'[^']*'/\$1'$DOMAIN'/" "$FLUX_DIR/config/application.php"
grep -q "'ForceHTTPS'" "$FLUX_DIR/config/application.php" && \
  perl -0pi -e "s/('ForceHTTPS'\s*=>\s*)(true|false)/\$1true/" "$FLUX_DIR/config/application.php" || true
PHPV=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')
sed -i "s#^env\[SERVER_URL\].*#env[SERVER_URL] = https://$DOMAIN#" /etc/php/$PHPV/fpm/pool.d/www.conf
systemctl restart php${PHPV}-fpm
systemctl reload nginx

echo
echo "Pronto."
echo "  Site:    https://$DOMAIN/"
echo "  FluxCP:  https://$DOMAIN/fluxcp/"
echo "  No cliente do jogo continue usando o IP 189.24.30.78 (portas 6900/6121/5121)."
