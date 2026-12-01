#!/usr/bin/env bash
# Preparação inicial da VPS (Ubuntu 24.04). Rodar UMA vez como root.
# Uso: DEPLOY_PUBKEY="ssh-ed25519 AAAA..." bash setup-vps.sh
set -euo pipefail
: "${DEPLOY_PUBKEY:?Defina DEPLOY_PUBKEY com a chave publica}"

apt-get update && apt-get -y upgrade
apt-get -y install ufw fail2ban nginx rsync unattended-upgrades

# Usuario de deploy (sem senha, so chave SSH)
id deploy &>/dev/null || adduser --disabled-password --gecos "" deploy
install -d -m 700 -o deploy -g deploy /home/deploy/.ssh
echo "$DEPLOY_PUBKEY" > /home/deploy/.ssh/authorized_keys
chown deploy:deploy /home/deploy/.ssh/authorized_keys; chmod 600 /home/deploy/.ssh/authorized_keys

# Pasta do site
install -d -o deploy -g www-data -m 755 /var/www/ragnaverse

# Firewall: SSH, web e portas do jogo. MySQL (3306) fica FECHADO.
ufw default deny incoming; ufw default allow outgoing
ufw allow 22/tcp; ufw allow 80/tcp; ufw allow 443/tcp
ufw allow 6900/tcp; ufw allow 6121/tcp; ufw allow 5121/tcp
ufw --force enable
systemctl enable --now fail2ban

echo "OK. TESTE o login como 'deploy' em OUTRA janela antes de desativar root/senha no SSH."
