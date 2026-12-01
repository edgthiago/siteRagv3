#!/usr/bin/env bash
# Preenche o Banco de itens e o Banco de monstros do painel (FluxCP).
# O FluxCP le as tabelas item_db / mob_db (pre-renovacao) ou item_db_re / mob_db_re (renovacao), mas o rAthena novo guarda os dados em arquivos YAML.
# Este script compila a ferramenta oficial yaml2sql, converte os YAML em SQL e importa so essas tabelas.
# Pode rodar de novo quando atualizar o rAthena (usa REPLACE INTO, nao apaga nada).
# Rode como root na VPS:  bash import-item-mob-db.sh
set -euo pipefail

RA_USER=ragnarok
RA_DIR=/home/$RA_USER/rathena
CRED=/root/rathena-credentials.txt
[ -f "$CRED" ] || { echo "Falta $CRED"; exit 1; }
[ -d "$RA_DIR" ] || { echo "Falta $RA_DIR"; exit 1; }
# shellcheck disable=SC1090
. "$CRED"

# Modo do servidor compilado: renovacao usa tabelas *_re; pre-renovacao usa as sem sufixo
# (sem 'grep -q': com pipefail ele faz o strings receber SIGPIPE e a deteccao falha num binario grande)
npre=$(strings "$RA_DIR/map-server" 2>/dev/null | grep -c 'db/pre-re/' || true)
if [ "${npre:-0}" -gt 0 ]; then SUF=""; MODO="pre-renovacao"; else SUF="_re"; MODO="renovacao"; fi
echo "==> Modo do servidor: $MODO (tabelas item_db${SUF} e mob_db${SUF})"

echo "==> Compilando o yaml2sql (pode levar alguns minutos)"
if ! sudo -u "$RA_USER" bash -c "cd $RA_DIR && make -C src/tool yaml2sql -j\$(nproc)"; then
  echo "   Tentando pelo alvo geral de ferramentas..."
  sudo -u "$RA_USER" bash -c "cd $RA_DIR && make tools -j\$(nproc)"
fi
[ -x "$RA_DIR/yaml2sql" ] || { echo "yaml2sql nao foi gerado em $RA_DIR"; exit 1; }

echo "==> Guardando copia dos arquivos SQL que serao sobrescritos"
for f in mob_db${SUF} mob_db2${SUF} item_db2${SUF}; do
  [ -f "$RA_DIR/sql-files/$f.sql" ] && [ ! -f "$RA_DIR/sql-files/$f.sql.orig" ] && cp "$RA_DIR/sql-files/$f.sql" "$RA_DIR/sql-files/$f.sql.orig"
done

echo "==> Convertendo YAML para SQL (responde Y a todas as perguntas)"
# a ferramenta pergunta Y/N por arquivo e le uma tecla por vez: manda so letras Y, sem Enter
sudo -u "$RA_USER" bash -c "cd $RA_DIR && printf 'Y%.0s' \$(seq 1 80) | ./yaml2sql"

echo "==> Importando no banco $DB_NAME"
for t in item_db${SUF}_usable item_db${SUF}_equip item_db${SUF}_etc item_db2${SUF} mob_db${SUF} mob_db2${SUF}; do
  f="$RA_DIR/sql-files/$t.sql"
  if [ -f "$f" ] && grep -q "REPLACE INTO" "$f"; then
    mariadb "$DB_NAME" < "$f" && echo "   importado $t"
  else
    echo "   sem dados em $t (ok se for item_db2/mob_db2, que sao so para itens personalizados)"
  fi
done

echo
echo "Itens:    $(mariadb -N "$DB_NAME" -e "SELECT COUNT(*) FROM item_db${SUF}")"
echo "Monstros: $(mariadb -N "$DB_NAME" -e "SELECT COUNT(*) FROM mob_db${SUF}")"
echo "Pronto. Abra o painel: Banco de itens e Banco de monstros (Ctrl+F5)."
