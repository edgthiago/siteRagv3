#!/usr/bin/env bash
# Liga as pastas de override do rAthena ao repositorio via link simbolico.
# Uso: bash link-rathena.sh /caminho/do/rathena   (rodar com o usuario dono do rAthena)
# Conteudo ja existente e COPIADO para o repositorio (sem sobrescrever) e a pasta original
# e guardada como <pasta>.orig-<data>, nunca apagada.
set -euo pipefail
RA="${1:?Informe o caminho do rAthena, ex.: /home/rathena/rathena}"
REPO="${REPO_DIR:-/opt/ragnaverse}"
TS=$(date +%Y%m%d%H%M%S)

[ -d "$RA/npc" ] || { echo "Nao parece um rAthena: $RA/npc nao existe"; exit 1; }

for d in npc/custom conf/import db/import; do
  src="$REPO/server/$d"; dst="$RA/$d"
  mkdir -p "$src" "$(dirname "$dst")"
  if [ -L "$dst" ]; then echo "ja e link: $dst"; continue; fi
  if [ -d "$dst" ]; then
    cp -an "$dst/." "$src/"
    mv "$dst" "$dst.orig-$TS"
    echo "original guardado em $dst.orig-$TS"
  fi
  ln -s "$src" "$dst"
  echo "link: $dst -> $src"
done
echo
echo "Lembre: scripts em npc/custom so carregam se listados em $RA/npc/scripts_custom.conf (ex.: npc: npc/custom/evento.txt)"
echo "Depois de editar: @reloadscript no jogo. Commit e push para guardar no GitHub."
