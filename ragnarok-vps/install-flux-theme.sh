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

# 3) barra de navegacao do site ao lado do logo (e o logo leva ao site)
if 'site-nav' not in s:
    nav = ('<nav class="site-nav" aria-label="Site"><a href="/">Início</a><a href="/wiki.html">Wiki</a>'
           '<a href="/download.html">Download</a><a href="/noticias.html">Notícias</a><a href="/doacoes.html">Doações</a></nav>')
    s, n = re.subn(r'(<img src="/assets/logo\.png" id="logo"[^>]*/>\s*</a>)', lambda m: m.group(1) + '\n\t\t\t\t\t' + nav, s, count=1)
    if n != 1:
        sys.exit('Nao encontrei o logo para inserir a barra do site')
    s = re.sub(r'<a href="(?:<\?.*?\?>|[^"])*"\s*>(\s*<img src="/assets/logo\.png")', r'<a href="/">\1', s, count=1, flags=re.S)

# 4) favicon
s = s.replace('href="./favicon.ico"', 'href="/assets/icon-32.png"')
open(p, 'w', encoding='utf-8').write(s)
PY

# complemento de traducao em portugues (js/flux-pt.js): carregado no footer.php do painel
FOOTER="$FLUX_DIR/themes/default/footer.php"
if [ -f "$FOOTER" ] && ! grep -q 'flux-pt.js' "$FOOTER"; then
  [ -f "$FOOTER.orig" ] || cp "$FOOTER" "$FOOTER.orig"
  python3 - "$FOOTER" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
tag = '<script src="/js/flux-pt.js" defer></script>\n'
if '</body>' in s:
    s = s.replace('</body>', tag + '</body>', 1)
else:
    s += '\n' + tag
open(p, 'w', encoding='utf-8').write(s)
PY
fi

# titulo do painel
if [ -f "$APPCONF" ]; then
  perl -0pi -e "s/('SiteTitle'\s*=>\s*)'[^']*'/\$1'RagnaVerse'/" "$APPCONF"
  # idioma padrao em portugues (so se o arquivo de idioma existir)
  if [ -f "$FLUX_DIR/lang/pt_br.php" ]; then
    perl -0pi -e "s/('DefaultLanguage'\s*=>\s*)'[^']*'/\$1'pt_br'/" "$APPCONF"
  fi
fi

echo "Tema aplicado. Recarregue o painel com Ctrl+F5."
