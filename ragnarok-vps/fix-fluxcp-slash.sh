#!/usr/bin/env bash
# Faz /fluxcp (sem barra) redirecionar para /fluxcp/ no nginx, sem mexer no HTTPS.
set -euo pipefail
CONF=/etc/nginx/sites-available/ragnaverse
[ -f "$CONF" ] || { echo "Falta $CONF"; exit 1; }
if grep -q 'location = /fluxcp ' "$CONF"; then echo "Ja esta aplicado."; exit 0; fi
cp "$CONF" "$CONF.bak"
python3 - "$CONF" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
marker = "location ^~ /fluxcp/ {"
if marker not in s:
    sys.exit("Nao achei o bloco do FluxCP no nginx")
add = "location = /fluxcp { return 301 /fluxcp/$is_args$args; }\n\n    "
s = s.replace(marker, add + marker, 1)
open(p, "w").write(s)
PY
nginx -t
systemctl reload nginx
echo "OK: /fluxcp agora redireciona para /fluxcp/"
