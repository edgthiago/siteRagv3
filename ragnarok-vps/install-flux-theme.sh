#!/usr/bin/env bash
# Aplica o visual RagnaVerse (logo + css/flux-theme.css) no FluxCP.
# Rode como root DEPOIS de atualizar o site (o css vem do repositorio):  bash install-flux-theme.sh
set -euo pipefail

FLUX_DIR="${FLUX_DIR:-/var/www/fluxcp}"
SITE_DIR="${SITE_DIR:-/var/www/ragnaverse}"
HEADER="$FLUX_DIR/themes/default/header.php"
APPCONF="$FLUX_DIR/config/application.php"

[ -f "$HEADER" ] || { echo "Nao achei $HEADER"; exit 1; }
[ -f "$SITE_DIR/css/flux-theme.css" ] || { echo "Falta $SITE_DIR/css/flux-theme.css (atualize o site primeiro)"; exit 1; }
[ -f "$SITE_DIR/assets/logo.png" ] || { echo "Falta $SITE_DIR/assets/logo.png (atualize o site primeiro)"; exit 1; }

[ -f "$HEADER.orig" ] || cp "$HEADER" "$HEADER.orig"

python3 - "$HEADER" <<'PY'
import re, sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()

# 1) css do tema e fontes, logo depois do flux.css
if 'flux-theme.css' not in s:
    s, n = re.subn(
        r"(<link rel=\"stylesheet\" href=\"<\?php echo \$this->themePath\('css/flux\.css'\) \?>\"[^>]*/>)",
        r'''\1
		<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,700;12..96,800&family=Figtree:wght@400;600;700&display=swap" />
		<link rel="stylesheet" href="/css/flux-theme.css" type="text/css" media="screen" charset="utf-8" />''',
        s, count=1)
    if n != 1:
        sys.exit('Nao encontrei a linha do flux.css em header.php')

# 2) logo
s, n = re.subn(
    r'<img src="<\?php echo \$this->themePath\(\$session->account->group_level.*?\?>" id="logo" />',
    '<img src="/assets/logo.png" id="logo" alt="RagnaVerse" />', s, count=1, flags=re.S)
if n != 1 and '/assets/logo.png' not in s:
    sys.exit('Nao encontrei a tag do logo em header.php')

# 3) favicon
s = s.replace('href="./favicon.ico"', 'href="/assets/icon-32.png"')
open(p, 'w', encoding='utf-8').write(s)
PY

# titulo do painel
if [ -f "$APPCONF" ]; then
  perl -0pi -e "s/('SiteTitle'\s*=>\s*)'[^']*'/\$1'RagnaVerse'/" "$APPCONF"
fi

echo "Tema aplicado. Recarregue o painel com Ctrl+F5."
