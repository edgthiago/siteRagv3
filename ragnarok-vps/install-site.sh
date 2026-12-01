#!/usr/bin/env bash
# Publica o site RagnaVerse na raiz (/) e deixa o FluxCP em /fluxcp/.
# Rode como root DEPOIS de install-rathena.sh e install-fluxcp.sh:  bash install-site.sh
set -euo pipefail

REPO="${REPO:-https://github.com/edgthiago/siteRagv3.git}"
BRANCH="${BRANCH:-claude/funny-turing-jimsm4}"
SITE_HOST="${SITE_HOST:-srv2216329.hstgr.cloud}"
SITE_DIR=/var/www/ragnaverse
FLUX_DIR=/var/www/fluxcp
CRED=/root/rathena-credentials.txt

[ "$(id -u)" -eq 0 ] || { echo "Rode como root"; exit 1; }
[ -f "$CRED" ] || { echo "Falta $CRED (rode install-rathena.sh)"; exit 1; }
[ -d "$FLUX_DIR" ] || { echo "Falta $FLUX_DIR (rode install-fluxcp.sh)"; exit 1; }
# shellcheck disable=SC1090
. "$CRED"

PHPV=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')
SOCK=/run/php/php${PHPV}-fpm.sock

echo "==> Codigo do site ($BRANCH)"
git config --global --add safe.directory "$SITE_DIR" 2>/dev/null || true
if [ -d "$SITE_DIR/.git" ]; then
  git -C "$SITE_DIR" fetch --depth 1 origin "$BRANCH"
  git -C "$SITE_DIR" reset --hard FETCH_HEAD
else
  git clone --depth 1 --branch "$BRANCH" "$REPO" "$SITE_DIR"
fi
chown -R www-data:www-data "$SITE_DIR"

echo "==> PHP: variaveis de ambiente do banco para a API do site"
echo 'variables_order = "EGPCS"' > /etc/php/$PHPV/fpm/conf.d/98-ragnaverse.ini
POOL=/etc/php/$PHPV/fpm/pool.d/www.conf
sed -i '/; BEGIN ragnaverse/,/; END ragnaverse/d' "$POOL"
cat >> "$POOL" <<EOF
; BEGIN ragnaverse
env[DB_HOST] = localhost
env[DB_USER] = $DB_USER
env[DB_PASS] = $DB_PASS
env[DB_MAIN] = $DB_NAME
env[DB_CHAR] = $DB_NAME
env[DB_LOG] = $DB_NAME
env[SERVER_URL] = http://$SITE_HOST
; END ragnaverse
EOF
systemctl restart php${PHPV}-fpm

echo "==> FluxCP em /fluxcp/"
perl -0pi -e "s/('BaseURI'\s*=>\s*)'[^']*'/\$1'fluxcp'/" "$FLUX_DIR/config/application.php"

echo "==> nginx"
cat > /etc/nginx/sites-available/ragnaverse <<'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;

    root /var/www/ragnaverse;
    index index.html;

    # Cadastro e login reais ficam no FluxCP
    location = /cadastro.html { return 302 /fluxcp/?module=account&action=create; }
    location = /login.html    { return 302 /fluxcp/?module=account&action=login; }

    # Arquivos que nao devem ser publicos
    location ~ ^/(config|includes|ragnarok-vps|\.git|\.github)(/|$) { deny all; }
    location ~ ^/(Dockerfile|docker-compose\.yml|deploy\.sh|env\.example|README\.md|theme_fluxcp_.*)$ { deny all; }

    location / {
        try_files $uri $uri/ =404;
    }

    # API do site (status, ranking, noticias)
    location ^~ /api/ {
        try_files $uri /api/index.php?$query_string;
        location ~ \.php$ {
            include snippets/fastcgi-php.conf;
            fastcgi_pass unix:__SOCK__;
        }
    }

    # /fluxcp sem barra (o FluxCP redireciona assim)
    location = /fluxcp { return 301 /fluxcp/$is_args$args; }

    # FluxCP (a pasta fisica e /var/www/fluxcp)
    location ^~ /fluxcp/ {
        root /var/www;
        index index.php;
        try_files $uri $uri/ /fluxcp/index.php?$query_string;

        location ~ ^/fluxcp/(config|lib|modules|addons|lang)/ { deny all; }
        location ~ ^/fluxcp/data/(logs|tmp|itemshop)/ { deny all; }
        location ~ /\.(?!well-known) { deny all; }
        location ~ \.php$ {
            include snippets/fastcgi-php.conf;
            fastcgi_pass unix:__SOCK__;
        }
    }
}
EOF
sed -i "s#__SOCK__#$SOCK#g" /etc/nginx/sites-available/ragnaverse
ln -sf /etc/nginx/sites-available/ragnaverse /etc/nginx/sites-enabled/ragnaverse
rm -f /etc/nginx/sites-enabled/fluxcp /etc/nginx/sites-enabled/default
nginx -t
systemctl reload nginx

echo
echo "Pronto."
echo "  Site:    http://$SITE_HOST/"
echo "  FluxCP:  http://$SITE_HOST/fluxcp/"
echo "  Status:  http://$SITE_HOST/api/?endpoint=status"
