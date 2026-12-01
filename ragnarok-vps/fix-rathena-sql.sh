#!/usr/bin/env bash
# Importa o que faltou na instalacao: tabelas do web service (web.sql) e dados da roleta.
# Seguro para rodar mais de uma vez. Rode como root na VPS.
set -euo pipefail
CRED=/root/rathena-credentials.txt
SQLDIR=/home/ragnarok/rathena/sql-files
[ -f "$CRED" ] || { echo "Falta $CRED"; exit 1; }
[ -d "$SQLDIR" ] || { echo "Falta $SQLDIR"; exit 1; }
# shellcheck disable=SC1090
. "$CRED"

# web.sql so usa CREATE TABLE IF NOT EXISTS
mariadb "$DB_NAME" < "$SQLDIR/web.sql" && echo "web.sql importado"

# dados da roleta: so insere se a tabela estiver vazia (evita duplicar)
rows=$(mariadb -N "$DB_NAME" -e "SELECT COUNT(*) FROM db_roulette")
if [ "$rows" = "0" ]; then
  mariadb "$DB_NAME" < "$SQLDIR/roulette_default_data.sql" && echo "dados da roleta importados"
else
  echo "roleta ja tem dados ($rows linhas)"
fi
echo "Pronto."
