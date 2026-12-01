#!/usr/bin/env bash
# Preparacao inicial da VPS (Ubuntu 24.04). Rodar UMA vez como root.
# Modelo: o repositorio clonado em /opt/ragnaverse e a propria pasta de trabalho.
#  - Nginx serve /opt/ragnaverse/site direto
#  - rAthena usa links simbolicos para /opt/ragnaverse/server/* (ver scripts/link-rathena.sh)
# Uso: bash setup-vps.sh   (opcional: DEV_PUBKEY="ssh-ed25519 ..." para login SSH do usuario dev)
set -euo pipefail

apt-get update && apt-get -y upgrade
apt-get -y install ufw fail2ban nginx git rsync unattended-upgrades \
  php-fpm php-mysql php-curl php-mbstring php-xml certbot python3-certbot-nginx

# Usuario de trabalho SEM root (e onde o Claude Code vai rodar)
id dev &>/dev/null || adduser --disabled-password --gecos "" dev
install -d -m 700 -o dev -g dev /home/dev/.ssh
if [ -n "${DEV_PUBKEY:-}" ]; then
  echo "$DEV_PUBKEY" > /home/dev/.ssh/authorized_keys
  chown dev:dev /home/dev/.ssh/authorized_keys; chmod 600 /home/dev/.ssh/authorized_keys
fi
# Unico sudo permitido: recarregar servicos web
cat > /etc/sudoers.d/dev-web <<'SUDO'
dev ALL=(root) NOPASSWD: /usr/bin/systemctl reload nginx, /usr/bin/systemctl reload php8.3-fpm
SUDO
chmod 440 /etc/sudoers.d/dev-web; visudo -cf /etc/sudoers.d/dev-web

# Chave do usuario dev para o GitHub (precisa de permissao de ESCRITA para o push)
[ -f /home/dev/.ssh/github ] || sudo -u dev ssh-keygen -t ed25519 -N "" -f /home/dev/.ssh/github -C "vps-dev"
sudo -u dev bash -c 'ssh-keyscan -H github.com >> ~/.ssh/known_hosts 2>/dev/null
printf "Host github.com\n  IdentityFile ~/.ssh/github\n  IdentitiesOnly yes\n" > ~/.ssh/config; chmod 600 ~/.ssh/config'
sudo -u dev git config --global user.name "RagnaVerse VPS"
sudo -u dev git config --global user.email "vps@ragnaverse.invalid"

install -d -o dev -g dev -m 755 /opt/ragnaverse

# Nginx: raiz = site/ dentro do repositorio (HTTP por enquanto; HTTPS via certbot depois)
cat > /etc/nginx/sites-available/ragnaverse <<'NGINX'
server {
    listen 80 default_server;
    server_name _;
    root /opt/ragnaverse/site;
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

# UFW por cima do firewall da Hostinger (que ja restringe o SSH ao seu IP)
ufw default deny incoming; ufw default allow outgoing
ufw allow 22/tcp; ufw allow 80/tcp; ufw allow 443/tcp
ufw allow 6900/tcp; ufw allow 6121/tcp; ufw allow 5121/tcp
ufw --force enable
systemctl enable --now fail2ban

echo
echo "=== PROXIMOS PASSOS ==="
echo "1) GitHub > repo siteRagv3 > Settings > Deploy keys > Add: marque 'Allow write access' e cole:"
cat /home/dev/.ssh/github.pub
echo "2) sudo -u dev git clone git@github.com:edgthiago/siteRagv3.git /opt/ragnaverse"
echo "3) (se o PR ainda nao foi mesclado) cd /opt/ragnaverse && sudo -u dev git checkout claude/inspiring-euler-ceddtp"
echo "4) Abra http://IP-DA-VPS no navegador"
echo "5) Quando o rAthena estiver instalado: sudo -u <dono-do-rathena> bash /opt/ragnaverse/scripts/link-rathena.sh /caminho/rathena"
