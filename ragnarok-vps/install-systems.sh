#!/usr/bin/env bash
# Configura no servidor o que a Wiki do site descreve:
#  1) comandos uteis para todo jogador (grupo 0), que no rAthena padrao quase nao tem comandos;
#  2) o VIP nativo do rAthena com os valores prometidos na pagina de doacoes.
# Seguro para repetir: so reinicia o map-server se algo mudou. Rode como root na VPS.
set -euo pipefail

RA=/home/ragnarok/rathena
IMP=$RA/conf/import
GROUPS_FILE=$IMP/groups.yml
BATTLE_FILE=$IMP/battle_conf.txt

[ "$(id -u)" -eq 0 ] || { echo "Rode como root"; exit 1; }
[ -d "$IMP" ] || { echo "Falta $IMP (rode install-rathena.sh)"; exit 1; }

before=$(cat "$GROUPS_FILE" "$BATTLE_FILE" 2>/dev/null | md5sum)

# ---------- 1) Comandos do jogador (grupo 0 = toda conta nova) ----------
if [ -f "$GROUPS_FILE" ] && ! grep -q "RagnaVerse" "$GROUPS_FILE"; then
  cp "$GROUPS_FILE" "$GROUPS_FILE.bak"
fi
cat > "$GROUPS_FILE" <<'EOF'
# RagnaVerse: comandos liberados para todo jogador (grupo 0).
# A conta VIP (grupo 5) herda estes comandos.
Header:
  Type: PLAYER_GROUP_DB
  Version: 1

Body:
  - Id: 0
    Commands:
      commands: true
      help: true
      rates: true
      uptime: true
      servertime: true
      exp: true
      showexp: true
      showzeny: true
      showdelay: true
      mobinfo: true
      iteminfo: true
      whodrops: true
      whereis: true
      autoloot: true
      alootid: true
      autoloottype: true
      autotrade: true
      noask: true
      noks: true
      request: true
      channel: true
      langtype: true
      refresh: true
      hominfo: true
      homstats: true
      jailtime: true
EOF

# ---------- 2) VIP (bloco gerenciado) ----------
touch "$BATTLE_FILE"
python3 - "$BATTLE_FILE" <<'PY'
import re, sys
p = sys.argv[1]
s = open(p).read()
s = re.sub(r"// BEGIN ragnaverse-vip.*?// END ragnaverse-vip\n?", "", s, flags=re.S)
block = """// BEGIN ragnaverse-vip
// VIP: valores iguais aos da pagina de doacoes do site
vip_base_exp_increase: 30
vip_job_exp_increase: 30
vip_drop_increase: 10
// Sem dispensa de pedras preciosas em habilidades (padrao do rAthena seria 2)
vip_gemstone: 0
// Armazem maior para VIP (padrao do rAthena: +300 espacos)
vip_storage_increase: 300
// END ragnaverse-vip
"""
open(p, "w").write(s.rstrip("\n") + ("\n\n" if s.strip() else "") + block)
PY
chown -R ragnarok:ragnarok "$IMP"

after=$(cat "$GROUPS_FILE" "$BATTLE_FILE" | md5sum)
if [ "$before" = "$after" ]; then
  echo "Nada mudou, map-server nao foi reiniciado."
  exit 0
fi

echo "==> Reiniciando o map-server para carregar as mudancas"
systemctl restart rathena-map
sleep 8
echo "==> Avisos do map-server (se aparecer 'Unknown atcommand' ou 'already has', me mande):"
journalctl -u rathena-map --since "-40s" --no-pager | grep -i -E "groups|atcommand|already has|does not have|vip|error" || echo "(nenhum aviso)"
systemctl is-active rathena-map
echo
echo "Pronto. Para dar VIP a um jogador, logado como admin no jogo:  @vip +30d NomeDoPersonagem"
