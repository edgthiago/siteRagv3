#!/usr/bin/env bash
# Instala um servidor de Ragnarok Online (rAthena, PRE-RENOVACAO classico 99/70, cliente 2022-04-06)
# em Ubuntu 24.04. Rode como root:  bash install-rathena.sh
set -euo pipefail

PUBLIC_IP="${PUBLIC_IP:-189.24.30.78}"   # IP publico da VPS
PACKETVER="${PACKETVER:-20220406}"       # versao do cliente
RA_USER=ragnarok
RA_HOME=/home/$RA_USER
RA_DIR=$RA_HOME/rathena
DB_NAME=ragnarok
DB_USER=ragnarok
CRED=/root/rathena-credentials.txt

[ "$(id -u)" -eq 0 ] || { echo "Rode como root"; exit 1; }

echo "==> Pacotes"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y build-essential git zlib1g-dev libssl-dev libpcre3-dev \
  libmariadb-dev libmariadb-dev-compat mariadb-server openssl

systemctl enable --now mariadb

echo "==> Usuario do sistema"
id "$RA_USER" >/dev/null 2>&1 || useradd -m -s /bin/bash "$RA_USER"

echo "==> Credenciais"
if [ ! -f "$CRED" ]; then
  DB_PASS=$(openssl rand -hex 16)
  INTER_PASS=$(openssl rand -hex 8)  # rAthena aceita no maximo 23 caracteres
  umask 077
  cat > "$CRED" <<EOF
DB_USER=$DB_USER
DB_PASS=$DB_PASS
DB_NAME=$DB_NAME
INTER_USER=s1
INTER_PASS=$INTER_PASS
EOF
fi
# shellcheck disable=SC1090
. "$CRED"

echo "==> Banco de dados"
mariadb <<EOF
CREATE DATABASE IF NOT EXISTS $DB_NAME CHARACTER SET utf8mb4;
CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASS';
ALTER USER '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASS';
GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'localhost';
FLUSH PRIVILEGES;
EOF

echo "==> Codigo-fonte"
if [ ! -d "$RA_DIR" ]; then
  sudo -u "$RA_USER" git clone --depth 1 https://github.com/rathena/rathena.git "$RA_DIR"
fi

echo "==> Compilando (pode levar alguns minutos)"
sudo -u "$RA_USER" bash -c "cd $RA_DIR && ./configure --enable-prere=yes --enable-packetver=$PACKETVER && make clean && make server -j\$(nproc)"

echo "==> Tabelas do banco"
if [ "$(mariadb -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$DB_NAME' AND table_name='login'")" = "0" ]; then
  for f in main logs; do mariadb "$DB_NAME" < "$RA_DIR/sql-files/$f.sql"; done
fi
# troca a senha padrao da conta interna s1/p1
mariadb "$DB_NAME" -e "UPDATE login SET user_pass='$INTER_PASS' WHERE userid='s1' AND account_id=1;"

echo "==> Configuracao"
IMP=$RA_DIR/conf/import
mkdir -p "$IMP"
cat > "$IMP/inter_conf.txt" <<EOF
login_server_ip: 127.0.0.1
login_server_id: $DB_USER
login_server_pw: $DB_PASS
login_server_db: $DB_NAME
ipban_db_ip: 127.0.0.1
ipban_db_id: $DB_USER
ipban_db_pw: $DB_PASS
ipban_db_db: $DB_NAME
char_server_ip: 127.0.0.1
char_server_id: $DB_USER
char_server_pw: $DB_PASS
char_server_db: $DB_NAME
map_server_ip: 127.0.0.1
map_server_id: $DB_USER
map_server_pw: $DB_PASS
map_server_db: $DB_NAME
web_server_ip: 127.0.0.1
web_server_id: $DB_USER
web_server_pw: $DB_PASS
web_server_db: $DB_NAME
log_db_ip: 127.0.0.1
log_db_id: $DB_USER
log_db_pw: $DB_PASS
log_db_db: $DB_NAME
EOF
cat > "$IMP/char_conf.txt" <<EOF
userid: s1
passwd: $INTER_PASS
char_ip: $PUBLIC_IP
login_ip: 127.0.0.1
EOF
cat > "$IMP/map_conf.txt" <<EOF
userid: s1
passwd: $INTER_PASS
map_ip: $PUBLIC_IP
char_ip: 127.0.0.1
EOF
cat > "$IMP/login_conf.txt" <<EOF
new_account: yes
EOF
chown -R "$RA_USER:$RA_USER" "$IMP"

echo "==> Servicos systemd"
for s in login char map; do
  after="mariadb.service"
  [ "$s" = char ] && after="mariadb.service rathena-login.service"
  [ "$s" = map ]  && after="mariadb.service rathena-char.service"
  cat > /etc/systemd/system/rathena-$s.service <<EOF
[Unit]
Description=rAthena $s-server
After=$after
Requires=mariadb.service

[Service]
Type=simple
User=$RA_USER
WorkingDirectory=$RA_DIR
ExecStart=$RA_DIR/$s-server
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
done
systemctl daemon-reload
systemctl enable --now rathena-login rathena-char rathena-map

echo
echo "Pronto. Status:"
systemctl --no-pager --lines=0 status rathena-login rathena-char rathena-map | grep -E "●|Active" || true
echo
echo "Portas a liberar no firewall: 6900, 6121, 5121 (TCP)."
echo "Credenciais em $CRED"
echo "Para criar conta de jogo: no cliente, usuario_M (homem) ou usuario_F (mulher), com 'Novo' ao logar."
