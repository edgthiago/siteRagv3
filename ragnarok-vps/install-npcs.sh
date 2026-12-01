#!/usr/bin/env bash
# Liga os NPCs proprios do repositorio (server/npc/) ao rAthena, sem tocar em npc/custom (oficial):
#  1) cria o link  $RA/npc/ragnaverse -> $SITE/server/npc
#  2) registra em $RA/npc/scripts_custom.conf so os arquivos listados em server/npc/ativos.txt
# NAO reinicia nada. Depois de rodar, use @reloadscript no jogo.
# Seguro para repetir. Rode como root na VPS:  bash install-npcs.sh
set -euo pipefail

RA="${RA:-/home/ragnarok/rathena}"
SITE="${SITE:-/var/www/ragnaverse}"
SRC="$SITE/server/npc"
LINK="$RA/npc/ragnaverse"
CONF="$RA/npc/scripts_custom.conf"
ATIVOS="$SRC/ativos.txt"

[ "$(id -u)" -eq 0 ] || { echo "Rode como root"; exit 1; }
[ -d "$RA/npc" ] || { echo "Falta $RA/npc (rathena instalado?)"; exit 1; }
[ -d "$SRC" ] || { echo "Falta $SRC (atualize o site antes)"; exit 1; }

# 1) link simbolico
if [ -L "$LINK" ]; then
  [ "$(readlink "$LINK")" = "$SRC" ] || ln -sfn "$SRC" "$LINK"
elif [ -e "$LINK" ]; then
  echo "ERRO: $LINK existe e nao e um link. Mova-o antes de continuar."; exit 1
else
  ln -s "$SRC" "$LINK"
fi
echo "link ok: $LINK -> $SRC"

# 2) bloco gerenciado em scripts_custom.conf
touch "$CONF"
[ -f "$CONF.ragnaverse.bak" ] || cp -p "$CONF" "$CONF.ragnaverse.bak"
tmp=$(mktemp)
awk '/^\/\/ BEGIN ragnaverse-npcs/{skip=1} !skip{print} /^\/\/ END ragnaverse-npcs/{skip=0}' "$CONF" > "$tmp"
{
  echo "// BEGIN ragnaverse-npcs (gerenciado por ragnarok-vps/install-npcs.sh; edite server/npc/ativos.txt)"
  if [ -f "$ATIVOS" ]; then
    while IFS= read -r f; do
      f="${f%%#*}"
      f="$(printf '%s' "$f" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
      [ -n "$f" ] || continue
      case "$f" in */*|.*) echo "ignorado (nome invalido): $f" >&2; continue;; esac
      [ -f "$SRC/$f" ] || { echo "ignorado (nao existe): $f" >&2; continue; }
      echo "npc: npc/ragnaverse/$f"
    done < "$ATIVOS"
  fi
  echo "// END ragnaverse-npcs"
} >> "$tmp"
if cmp -s "$tmp" "$CONF"; then echo "scripts_custom.conf: sem mudancas"
else cat "$tmp" > "$CONF"; echo "scripts_custom.conf atualizado:"; grep -A20 'BEGIN ragnaverse-npcs' "$CONF"; fi
rm -f "$tmp"
echo "Pronto. No jogo, como GM: @reloadscript"
