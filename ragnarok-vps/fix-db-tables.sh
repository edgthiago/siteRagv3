#!/usr/bin/env bash
# Cria as tabelas de itens, monstros e habilidades de monstros que o FluxCP consulta (item_db_re, mob_db_re, mob_skill_db_re, etc.).
# No rAthena novo elas nascem vazias (os dados ficam nos arquivos YAML), mas sem elas o painel da erro.
# Rode como root na VPS.
set -euo pipefail
CRED=/root/rathena-credentials.txt
SQLDIR=/home/ragnarok/rathena/sql-files
[ -f "$CRED" ] || { echo "Falta $CRED"; exit 1; }
[ -d "$SQLDIR" ] || { echo "Falta $SQLDIR"; exit 1; }
# shellcheck disable=SC1090
. "$CRED"

for t in item_db_re item_db2_re mob_db_re mob_db2_re mob_skill_db_re mob_skill_db2_re item_db item_db2 mob_db mob_db2 mob_skill_db mob_skill_db2; do
  exists=$(mariadb -N "$DB_NAME" -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$DB_NAME' AND table_name='$t'")
  if [ "$exists" = "0" ]; then
    if [ -f "$SQLDIR/$t.sql" ]; then mariadb "$DB_NAME" < "$SQLDIR/$t.sql" && echo "criada  $t"; else echo "sem arquivo para $t"; fi
  else
    echo "ja existe $t"
  fi
done
echo "Pronto. Recarregue o painel."
