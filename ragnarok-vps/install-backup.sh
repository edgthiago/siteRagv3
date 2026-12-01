#!/usr/bin/env bash
# Backup diario do banco do jogo, com limpeza automatica e teste de restauracao.
# Rode como root na VPS:  bash install-backup.sh
set -euo pipefail

CRED=/root/rathena-credentials.txt
BACKUP_DIR=/var/backups/ragnaverse
KEEP_DAYS="${KEEP_DAYS:-14}"

[ "$(id -u)" -eq 0 ] || { echo "Rode como root"; exit 1; }
[ -f "$CRED" ] || { echo "Falta $CRED"; exit 1; }
# shellcheck disable=SC1090
. "$CRED"

DUMP=$(command -v mariadb-dump || command -v mysqldump || true)
[ -n "$DUMP" ] || { echo "mariadb-dump nao encontrado"; exit 1; }

install -d -m 700 "$BACKUP_DIR"

cat > /usr/local/bin/ragnaverse-backup <<EOS
#!/usr/bin/env bash
# Gera backup do banco '$DB_NAME' e dos arquivos de configuracao. Mantem $KEEP_DAYS dias.
set -euo pipefail
DIR=$BACKUP_DIR
STAMP=\$(date +%Y%m%d-%H%M%S)
umask 077
$DUMP --single-transaction --routines --events $DB_NAME | gzip -9 > "\$DIR/db-\$STAMP.sql.gz"
gzip -t "\$DIR/db-\$STAMP.sql.gz"
tar -czf "\$DIR/conf-\$STAMP.tar.gz" \\
  /home/ragnarok/rathena/conf/import \\
  /var/www/fluxcp/config \\
  /etc/nginx/sites-available \\
  /root/rathena-credentials.txt 2>/dev/null || true
find "\$DIR" -type f \\( -name 'db-*.sql.gz' -o -name 'conf-*.tar.gz' \\) -mtime +$KEEP_DAYS -delete
echo "\$(date '+%F %T') backup ok: db-\$STAMP.sql.gz (\$(du -h "\$DIR/db-\$STAMP.sql.gz" | cut -f1))"
EOS
chmod 700 /usr/local/bin/ragnaverse-backup

cat > /etc/cron.d/ragnaverse-backup <<EOC
# Backup diario do RagnaVerse as 04:15
15 4 * * * root /usr/local/bin/ragnaverse-backup >> /var/log/ragnaverse-backup.log 2>&1
EOC
chmod 644 /etc/cron.d/ragnaverse-backup

echo "==> Primeiro backup"
/usr/local/bin/ragnaverse-backup

echo "==> Teste de restauracao (banco temporario)"
LAST=$(ls -1t "$BACKUP_DIR"/db-*.sql.gz | head -1)
mariadb -e "DROP DATABASE IF EXISTS ragnaverse_restore_test; CREATE DATABASE ragnaverse_restore_test CHARACTER SET utf8mb4;"
gunzip -c "$LAST" | mariadb ragnaverse_restore_test
ORIG=$(mariadb -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$DB_NAME'")
REST=$(mariadb -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='ragnaverse_restore_test'")
mariadb -e "DROP DATABASE ragnaverse_restore_test;"
if [ "$ORIG" = "$REST" ] && [ "$ORIG" -gt 0 ]; then
  echo "Restauracao testada: $REST tabelas (igual ao banco original)."
else
  echo "ATENCAO: tabelas no original=$ORIG, restauradas=$REST"; exit 1
fi

echo
echo "Pronto. Backups em $BACKUP_DIR (guarda $KEEP_DAYS dias), todo dia as 04:15."
echo "Log: /var/log/ragnaverse-backup.log"
echo "IMPORTANTE: esta copia fica na propria VPS. Copie de vez em quando para outro lugar (seu computador ou um snapshot da Hostinger)."
echo "Para restaurar: gunzip -c ARQUIVO.sql.gz | mariadb $DB_NAME"
