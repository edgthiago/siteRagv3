#!/usr/bin/env bash
# Atualiza o site a partir do repositorio e aplica, em ordem, todos os ajustes da VPS.
# Todos os passos podem ser repetidos sem problema. Rode como root:  bash apply-all.sh
set -euo pipefail

BRANCH="${BRANCH:-main}"
SITE=/var/www/ragnaverse

[ "$(id -u)" -eq 0 ] || { echo "Rode como root"; exit 1; }
[ -d "$SITE/.git" ] || { echo "Falta $SITE (rode install-site.sh antes)"; exit 1; }

echo "=== Atualizando o site ($BRANCH)"
git config --global --add safe.directory "$SITE" 2>/dev/null || true
git -C "$SITE" fetch --depth 1 origin "$BRANCH"
git -C "$SITE" reset --hard FETCH_HEAD
chown -R www-data:www-data "$SITE"

S="$SITE/ragnarok-vps"
run() { echo; echo "=== $1"; bash "$S/$1"; }

run fix-fluxcp-slash.sh      # /fluxcp sem barra
run install-flux-theme.sh    # visual do painel
run fix-rathena-sql.sh       # web.sql e dados da roleta
run install-systems.sh      # comandos do jogador e VIP (reinicia o map-server so se algo mudou)
run fix-db-tables.sh         # tabelas auxiliares de itens/monstros (vazias) para o painel nao dar erro
run install-npcs.sh        # liga os NPCs de server/npc/ (nao reinicia nada)
run install-backup.sh        # backup diario + teste de restauracao

echo
echo "=== Tudo aplicado. Abra https://ragnaverse.tech/ com Ctrl+F5."
