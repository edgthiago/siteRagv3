#!/usr/bin/env bash
# Importa as tabelas do FluxCP direto no banco e marca como instaladas,
# sem usar o instalador web. Rode como root na VPS.
set -euo pipefail
SITE=/var/www/fluxcp
CRED=/root/rathena-credentials.txt
[ -f "$CRED" ] || { echo "Falta $CRED"; exit 1; }
# shellcheck disable=SC1090
. "$CRED"
SERVER=FluxRO

import_dir() {  # $1=pasta dos .sql  $2=pasta dos marcadores
  mkdir -p "$2"
  for f in $(ls "$1"/*.sql | awk -F. '{print $(NF-1) " " $0}' | sort -n | cut -d' ' -f2-); do
    base=$(basename "$f" .sql)          # ex: cp_banlog.20131213174201
    marker="$2/$base.txt"
    [ -f "$marker" ] && continue
    if mariadb --force "$DB_NAME" < "$f"; then
      : > "$marker"; echo "ok   $base"
    else
      echo "ERRO $base"
    fi
  done
}

import_dir "$SITE/data/schemas/logindb"   "$SITE/data/logs/schemas/logindb/$SERVER"
import_dir "$SITE/data/schemas/charmapdb" "$SITE/data/logs/schemas/charmapdb/$SERVER/$SERVER"
chown -R www-data:www-data "$SITE/data/logs/schemas"
echo "Pronto. Abra o site e recarregue com Ctrl+F5."
