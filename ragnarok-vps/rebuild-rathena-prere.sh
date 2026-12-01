#!/usr/bin/env bash
# Converte o rAthena da VPS de RENOVACAO para PRE-RENOVACAO (classico, nivel 99/70)
# e acerta o FluxCP/painel. Rode como root, SEM jogadores online:
#     CONFIRM=SIM bash rebuild-rathena-prere.sh
# Ordem (qualquer falha antes do passo 5 NAO derruba o servidor que esta no ar):
#  1) backup do banco, das configs e dos binarios atuais
#  2) confere que o rAthena traz o map_cache de pre-renovacao
#  3) recompila em pre-renovacao (se der erro, restaura os binarios antigos sozinho)
#  4) importa itens/monstros de pre-renovacao no banco (usado pelo painel)
#  5) para os 3 servicos, sobe de novo e confere que carregou db/pre-re
#  6) ajusta o FluxCP para pre-renovacao
# Pode ser repetido: se o servidor ja estiver em pre-renovacao, pula a compilacao.
set -euo pipefail

RA_USER=ragnarok
RA_DIR=/home/$RA_USER/rathena
CRED=/root/rathena-credentials.txt
FLUX=/var/www/fluxcp/config/servers.php
PACKETVER="${PACKETVER:-20220406}"   # versao do cliente (precisa combinar com o cliente distribuido)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BK="/root/backups/prere-$(date +%Y%m%d-%H%M%S)"
BINS="login-server char-server map-server"

[ "$(id -u)" -eq 0 ] || { echo "Rode como root"; exit 1; }
[ "${CONFIRM:-}" = "SIM" ] || { echo "Isto derruba o servidor de jogo por alguns minutos. Sem jogadores online, rode:  CONFIRM=SIM bash $0"; exit 1; }
[ -f "$CRED" ] || { echo "Falta $CRED"; exit 1; }
[ -d "$RA_DIR" ] || { echo "Falta $RA_DIR"; exit 1; }
# shellcheck disable=SC1090
. "$CRED"

# ATENCAO: nao usar 'grep -q' aqui. Com 'set -o pipefail' o grep -q fecha o pipe cedo, o strings
# recebe SIGPIPE (status 141) e a conferencia falha mesmo com o texto presente num binario grande.
is_prere() { local n; n=$(strings "$RA_DIR/map-server" 2>/dev/null | grep -c 'db/pre-re/' || true); [ "${n:-0}" -gt 0 ]; }

COMPILING=0
restore_bins() {
  echo "!! Falhou durante a compilacao. Restaurando os binarios antigos de $BK/bin ..."
  for b in $BINS; do cp -a --remove-destination "$BK/bin/$b" "$RA_DIR/$b"; done
  echo "   Binarios antigos restaurados. O servidor continua como estava (renovacao)."
}
trap '[ "$COMPILING" = 1 ] && restore_bins' ERR

echo "==> 1/6 Backup em $BK"
install -d -m 700 "$BK/bin"
DUMP=$(command -v mariadb-dump || command -v mysqldump || true)
[ -n "$DUMP" ] || { echo "mariadb-dump nao encontrado"; exit 1; }
"$DUMP" --single-transaction --routines --events "$DB_NAME" | gzip -9 > "$BK/db.sql.gz"
gzip -t "$BK/db.sql.gz"
tar -czf "$BK/conf.tar.gz" -C "$RA_DIR" conf/import
for b in $BINS; do cp -a "$RA_DIR/$b" "$BK/bin/$b"; done
[ -f "$FLUX" ] && cp -a "$FLUX" "$BK/servers.php"
echo "   backup ok: $(du -sh "$BK" | cut -f1)"

echo "==> 2/6 Conferindo arquivos de pre-renovacao"
[ -f "$RA_DIR/db/pre-re/map_cache.dat" ] || { echo "Falta $RA_DIR/db/pre-re/map_cache.dat. Nada foi alterado."; exit 1; }
[ -f "$RA_DIR/db/pre-re/job_exp.yml" ] || { echo "Falta $RA_DIR/db/pre-re/job_exp.yml. Nada foi alterado."; exit 1; }

echo "==> 3/6 Compilando em pre-renovacao (o servidor segue no ar com o binario antigo)"
if is_prere; then
  echo "   map-server ja esta em pre-renovacao; pulando a compilacao."
else
  COMPILING=1
  sudo -u "$RA_USER" bash -c "cd '$RA_DIR' && ./configure --enable-prere=yes --enable-packetver=$PACKETVER && make clean && make server -j\$(nproc)"
  for b in $BINS; do [ -x "$RA_DIR/$b" ] || { echo "ERRO: $b nao foi gerado"; false; }; done
  is_prere || { echo "ERRO: o novo map-server nao esta em pre-renovacao"; false; }
  COMPILING=0
  echo "   compilado em pre-renovacao (PACKETVER $PACKETVER)."
fi

echo "==> 4/6 Itens e monstros de pre-renovacao para o painel"
# as ferramentas (yaml2sql) tambem dependem do modo: limpa e recompila
rm -f "$RA_DIR/yaml2sql"
sudo -u "$RA_USER" bash -c "cd '$RA_DIR' && make -C src/tool clean" >/dev/null 2>&1 || true
bash "$SCRIPT_DIR/import-item-mob-db.sh"

echo "==> 5/6 Reiniciando o servidor de jogo"
systemctl stop rathena-map rathena-char rathena-login
systemctl start rathena-login; sleep 3
systemctl start rathena-char;  sleep 3
systemctl start rathena-map;   sleep 15
for s in login char map; do
  if ! systemctl is-active --quiet "rathena-$s"; then
    echo "ERRO: rathena-$s nao subiu. Ultimas linhas:"; journalctl -u "rathena-$s" -n 30 --no-pager
    echo "Para voltar ao modo anterior veja as instrucoes no fim deste arquivo (rollback)."; exit 1
  fi
done
n=$(journalctl -u rathena-map --since "-3min" --no-pager 2>/dev/null | grep -c 'db/pre-re' || true)
if [ "$n" -gt 0 ]; then echo "   map-server carregou db/pre-re ($n linhas no log)."
else echo "   AVISO: nao vi 'db/pre-re' no log do map-server; confira com: journalctl -u rathena-map -n 80"; fi

echo "==> 6/6 FluxCP"
if [ -f "$FLUX" ] && grep -qE "'Renewal'[[:space:]]*=>" "$FLUX"; then
  sed -i -E "s/('Renewal'[[:space:]]*=>[[:space:]]*)true/\1false/" "$FLUX"
  grep -n "'Renewal'" "$FLUX"
else
  echo "   AVISO: nao achei a opcao 'Renewal' em $FLUX. Abra o painel (Banco de itens) e confira se lista itens."
fi
systemctl reload php8.3-fpm 2>/dev/null || true

echo
echo "Pronto: servidor em PRE-RENOVACAO. Backup em $BK"
echo "Personagens criados antes da troca (testes) devem ser recriados."
echo "Teste: entre no jogo, crie um personagem, @blvl 99 e confira o teto de nivel."
echo
echo "ROLLBACK (voltar a renovacao):"
echo "  for b in $BINS; do cp -a --remove-destination $BK/bin/\$b $RA_DIR/\$b; done"
echo "  [ -f $BK/servers.php ] && cp -a $BK/servers.php $FLUX"
echo "  systemctl restart rathena-login rathena-char rathena-map"
