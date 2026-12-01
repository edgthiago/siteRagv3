#!/usr/bin/env bash
# Preparacao inicial da VPS (Ubuntu 24.04). Rodar UMA vez como root.
# Uso: bash setup-vps.sh   (opcional: DEPLOY_PUBKEY="ssh-ed25519 ..." para login SSH do usuario deploy)
set -euo pipefail

apt-get update && apt-get -y upgrade
apt-get -y install ufw fail2ban nginx rsync git unattended-upgrades \
  php-fpm php-mysql php-curl php-mbstring php-xml certbot python3-certbot-nginx

id deploy &>/dev/null || adduser --disabled-password --gecos "" deploy
install -d -m 700 -o deploy -g deploy /home/deploy/.ssh
if [ -n "${DEPLOY_PUBKEY:-}" ]; then
  echo "$DEPLOY_PUBKEY" > /home/deploy/.ssh/authorized_keys
  chown deploy:deploy /home/deploy/.ssh/authorized_keys; chmod 600 /home/deploy/.ssh/authorized_keys
fi

# Chave SOMENTE LEITURA para a VPS puxar o repositorio do GitHub
[ -f /home/deploy/.ssh/github_deploy ] || sudo -u deploy ssh-keygen -t ed25519 -N "" -f /home/deploy/.ssh/github_deploy -C "vps-deploy-readonly"
sudo -u deploy bash -c 'ssh-keyscan -H github.com >> ~/.ssh/known_hosts 2>/dev/null; printf "Host github.com\n  IdentityFile ~/.ssh/github_deploy\n  IdentitiesOnly yes\n" > ~/.ssh/config; chmod 600 ~/.ssh/config'

install -d -o deploy -g www-data -m 755 /var/www/ragnaverse /opt/ragnaverse
cat > /etc/ragnaverse-deploy.env <<'ENV'
REPO_DIR=/opt/ragnaverse
SITE_PATH=/var/www/ragnaverse
# Preencha quando o servidor rAthena estiver instalado, ex.: RATHENA_PATH=/home/rathena/rathena
RATHENA_PATH=
BRANCH=main
ENV

# Nginx (HTTP por enquanto; HTTPS com certbot depois de apontar o dominio)
cat > /etc/nginx/sites-available/ragnaverse <<'NGINX'
server {
    listen 80 default_server;
    server_name _;
    root /var/www/ragnaverse;
    index index.html index.php;
    location / { try_files $uri $uri/ =404; }
    location ~ ^/(config|includes)/ { deny all; }
    location ~ /\.(?!well-known) { deny all; }
    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.3-fpm.sock;
    }
}
NGINX
ln -sf /etc/nginx/sites-available/ragnaverse /etc/nginx/sites-enabled/ragnaverse
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl reload nginx

# Timer de deploy (a cada 1 min)
cat > /etc/systemd/system/ragnaverse-deploy.service <<'UNIT'
[Unit]
Description=Deploy RagnaVerse a partir do GitHub
[Service]
Type=oneshot
User=deploy
ExecStart=/opt/ragnaverse/scripts/deploy-pull.sh
UNIT
cat > /etc/systemd/system/ragnaverse-deploy.timer <<'UNIT'
[Unit]
Description=Roda o deploy do RagnaVerse a cada minuto
[Timer]
OnBootSec=1min
OnUnitActiveSec=1min
[Install]
WantedBy=timers.target
UNIT
systemctl daemon-reload

# UFW por cima do firewall da Hostinger (que ja restringe o SSH ao seu IP)
ufw default deny incoming; ufw default allow outgoing
ufw allow 22/tcp; ufw allow 80/tcp; ufw allow 443/tcp
ufw allow 6900/tcp; ufw allow 6121/tcp; ufw allow 5121/tcp
ufw --force enable
systemctl enable --now fail2ban

echo
echo "=== PROXIMOS PASSOS ==="
echo "1) Cadastre esta chave como Deploy key (read-only) em GitHub > repo > Settings > Deploy keys:"
cat /home/deploy/.ssh/github_deploy.pub
echo "2) sudo -u deploy git clone git@github.com:edgthiago/siteRagv3.git /opt/ragnaverse   (depois do merge na main)"
echo "3) systemctl enable --now ragnaverse-deploy.timer"
