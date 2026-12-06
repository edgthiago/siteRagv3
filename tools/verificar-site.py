#!/usr/bin/env python3
"""Verificacao do site RagnaVerse (roda no GitHub em cada PR e na maquina local).
Falha (codigo 1) se achar: link/imagem interna quebrado, ancora inexistente, menu diferente entre
paginas, URL antiga do IP em http, Google Fonts, pagina do sitemap inexistente, JS com erro de
sintaxe ou arquivo sensivel no repositorio. Uso: python3 tools/verificar-site.py"""
import glob, os, re, subprocess, sys

raiz = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(raiz)
erros = []
def erro(msg): erros.append(msg)

htmls = sorted(glob.glob('*.html'))
ids_por_pagina = {}
for f in htmls:
    t = open(f, encoding='utf-8').read()
    ids_por_pagina[f] = set(re.findall(r'\sid="([^"]+)"', t))

def alvo_existe(caminho):
    caminho = caminho.split('?')[0]
    if caminho in ('', '/'): return 'index.html'
    p = caminho.lstrip('/')
    return p if os.path.exists(p) else None

# 1) links, imagens, anchors
for f in htmls:
    t = open(f, encoding='utf-8').read()
    for attr, url in re.findall(r'\b(href|src)="([^"]*)"', t):
        if not url or re.match(r'(https?:|mailto:|tel:|data:|javascript:)', url) or url == '#': continue
        if url.startswith(('/fluxcp', '/api/', 'fluxcp')): continue
        pagina, _, anc = url.partition('#')
        if pagina.startswith('?'): continue
        if pagina == '': alvo = f
        else:
            alvo = alvo_existe(pagina) if pagina.startswith('/') else (pagina.split('?')[0] if os.path.exists(pagina.split('?')[0]) else None)
            if not alvo: erro('%s: %s "%s" aponta para arquivo que nao existe' % (f, attr, url)); continue
        if anc and alvo.endswith('.html') and anc not in ids_por_pagina.get(alvo, set()):
            erro('%s: ancora #%s nao existe em %s' % (f, anc, alvo))

# 2) menu igual em todas as paginas (ignora o destaque da pagina atual)
def menu(f):
    t = open(f, encoding='utf-8').read()
    m = re.search(r'(?s)<nav class="nav" id="nav".*?</nav>', t)
    if not m: return None
    return re.sub(r'\s+', ' ', m.group(0).replace(' aria-current="page"', '')).strip()
base = None
for f in htmls:
    m = menu(f)
    if m is None: continue
    if base is None: base = (f, m)
    elif m != base[1]: erro('%s: menu diferente do de %s (o menu precisa ser igual em todas as paginas)' % (f, base[0]))

# 3) coisas proibidas
for f in htmls:
    t = open(f, encoding='utf-8').read()
    if re.search(r'http://177\.155\.199\.116', t): erro('%s: URL antiga com o IP em http' % f)
    if 'fonts.googleapis.com' in t: erro('%s: usa Google Fonts (as fontes sao locais)' % f)
    if '<title>' not in t: erro('%s: sem <title>' % f)

# 4) sitemap
if os.path.exists('sitemap.xml'):
    for u in re.findall(r'<loc>https?://[^/]+/?([^<]*)</loc>', open('sitemap.xml', encoding='utf-8').read()):
        if u in ('', 'fluxcp/'): continue
        if not os.path.exists(u): erro('sitemap.xml: %s nao existe' % u)

# 5) JS (sintaxe) se houver node
for f in glob.glob('js/*.js') + ['sw.js']:
    try:
        r = subprocess.run(['node', '--check', f], capture_output=True, text=True)
        if r.returncode != 0: erro('%s: erro de sintaxe: %s' % (f, r.stderr.strip().splitlines()[0] if r.stderr else ''))
    except FileNotFoundError:
        break

# 6) arquivos sensiveis versionados
try:
    versionados = subprocess.run(['git', 'ls-files'], capture_output=True, text=True).stdout.splitlines()
except Exception:
    versionados = []
for p in versionados:
    pl = p.lower()
    if pl.endswith(('.env', '.sql', '.sql.gz', '.zip', '.pem', '.key')) or '/conf/import' in pl or pl.endswith('config/application.php'):
        if p != 'env.example': erro('arquivo sensivel no repositorio: %s' % p)

if erros:
    print('PROBLEMAS (%d):' % len(erros))
    for e in erros: print(' -', e)
    sys.exit(1)
print('OK: %d paginas, menu igual em todas, links e ancoras validos.' % len(htmls))
