#!/usr/bin/env python3
"""Checagem antes de abrir PR do site RagnaVerse (complementa tools/verificar-site.py).

Compara a branch atual com origin/main e aponta o que o verificar-site.py nao ve:
branch errada ou desatualizada, CACHE_NAME do sw.js sem incremento, pagina nova fora do
sitemap ou sem menu, possivel senha no diff, e mudancas que o auto-deploy NAO aplica sozinho
(NPCs do jogo, modulos do FluxCP, instaladores da VPS).

Uso (na raiz do repo):  python .claude/skills/publicar-site/scripts/checar.py
Saida: linhas ERRO (bloqueia o PR), AVISO (avisar o dono no PR) e OK. Codigo 1 se houver ERRO.
"""
import os, re, subprocess, sys

def git(*args):
    r = subprocess.run(['git', *args], capture_output=True, text=True, encoding='utf-8', errors='replace')
    return r.stdout.strip()

raiz = git('rev-parse', '--show-toplevel')
if not raiz:
    print('ERRO: rode dentro do repositorio do site (clone do GitHub).'); sys.exit(1)
os.chdir(raiz)

erros, avisos, oks = [], [], []

# 1) branch
branch = git('branch', '--show-current')
if branch in ('main', 'master', ''):
    erros.append('voce esta na "%s". Crie uma branch nova a partir da main (o dono faz o merge pelo PR).' % (branch or 'HEAD solto'))
else:
    oks.append('branch: %s' % branch)

git('fetch', '-q', 'origin', 'main')
atras = git('rev-list', '--count', 'HEAD..origin/main') or '0'
if atras != '0':
    avisos.append('a branch esta %s commit(s) atras da origin/main. Faca "git rebase origin/main" (ou merge) antes do PR.' % atras)

mudados = [l for l in git('diff', '--name-only', 'origin/main...HEAD').splitlines() if l]
mudados += [l for l in git('diff', '--name-only', 'HEAD').splitlines() if l and l not in mudados]
novos = [l for l in git('diff', '--name-only', '--diff-filter=A', 'origin/main...HEAD').splitlines() if l]
novos += [l for l in git('ls-files', '--others', '--exclude-standard').splitlines() if l]
if not mudados and not novos:
    avisos.append('nenhuma mudanca em relacao a origin/main.')

# 2) cache do service worker
def cache_name(texto):
    m = re.search(r"CACHE_NAME\s*=\s*'([^']+)'", texto or '')
    return m.group(1) if m else None
assets = [f for f in mudados + novos if re.match(r'(css/|js/|assets/|manifest\.json$)', f)]
if assets:
    antes = cache_name(git('show', 'origin/main:sw.js'))
    agora = cache_name(open('sw.js', encoding='utf-8').read()) if os.path.exists('sw.js') else None
    if antes and agora == antes:
        erros.append('mudou %s mas o CACHE_NAME do sw.js continua "%s". Incremente (ex.: v29 -> v30).' % (', '.join(sorted(set(assets))[:4]), antes))
    else:
        oks.append('CACHE_NAME: %s -> %s' % (antes, agora))

# 3) paginas novas: sitemap e menu
sitemap = open('sitemap.xml', encoding='utf-8').read() if os.path.exists('sitemap.xml') else ''
for f in sorted(set(novos)):
    if f.endswith('.html') and '/' not in f and f not in ('404.html',):
        t = open(f, encoding='utf-8').read()
        if '<nav class="nav" id="nav"' not in t and 'http-equiv="refresh"' not in t:
            erros.append('%s e pagina nova sem o menu. Copie o menu de outra pagina (ele e repetido em todas).' % f)
        if f not in sitemap:
            avisos.append('%s nao esta no sitemap.xml. Inclua se for pagina publica.' % f)
        oks.append('pagina nova: %s (lembre de linkar no menu de TODAS as paginas, se for entrar no menu)' % f)

# 4) possivel segredo no diff (so linhas adicionadas)
diff = git('diff', 'origin/main...HEAD', '-U0') + '\n' + git('diff', 'HEAD', '-U0')
padrao = re.compile(r'(?i)(senha|password|passwd|secret|token|api[_-]?key)(\s*[:=]\s*["\']?)([^\s"\'<>]{6,})')
arquivo = ''
for linha in diff.splitlines():
    if linha.startswith('+++ '):
        arquivo = linha[6:] if linha.startswith('+++ b/') else linha[4:]
    elif linha.startswith('+') and padrao.search(linha):
        # mostra so o nome do campo: o valor fica mascarado (regra do CLAUDE.md)
        mascarada = padrao.sub(lambda m: m.group(1) + m.group(2) + '****', linha[1:])
        erros.append('possivel senha/segredo no diff (%s): %s' % (arquivo or '?', mascarada.strip()[:90]))
proibidos = [f for f in mudados + novos if re.search(r'(^|/)(\.env|conf/import/|config/application\.php)|\.(sql|sql\.gz|zip|pem|key)$', f) and f != 'env.example']
for f in proibidos:
    erros.append('arquivo que nunca vai para o Git: %s' % f)

# 5) o que o auto-deploy nao aplica sozinho
npc = sorted({f for f in mudados + novos if f.startswith('server/npc/')})
if npc:
    avisos.append('NPCs mudaram (%s). O auto-deploy copia os arquivos, mas o jogo so carrega com @reloadscript ou restart do map-server: decisao do dono. Confira tambem o server/npc/ativos.txt.' % ', '.join(npc))
flux = sorted({f.split('/')[1] for f in mudados + novos if f.startswith('ragnarok-vps/fluxcp-')})
if flux:
    avisos.append('modulos do FluxCP mudaram (%s). O auto-deploy NAO atualiza C:\\fluxcp: depois do merge rodar o install-flux-*.ps1 correspondente na VPS.' % ', '.join(flux))
ps1 = sorted({f for f in mudados + novos if f.startswith('ragnarok-vps/') and f.endswith('.ps1')})
if ps1:
    avisos.append('instaladores da VPS mudaram (%s): so valem quando alguem roda na VPS.' % ', '.join(ps1))
if any(f in ('data/roadmap.json',) for f in mudados):
    oks.append('roadmap.json mudou: confira que "concluido" so vale para o que esta ligado no jogo (server/npc/ativos.txt).')

# 6) verificar-site.py (o mesmo do GitHub Actions)
r = subprocess.run([sys.executable, 'tools/verificar-site.py'], capture_output=True, text=True, encoding='utf-8', errors='replace')
saida = (r.stdout + r.stderr).strip()
(oks if r.returncode == 0 else erros).append('verificar-site.py: ' + saida.replace('\n', ' | '))

for e in erros: print('ERRO:', e)
for a in avisos: print('AVISO:', a)
for o in oks: print('OK:', o)
sys.exit(1 if erros else 0)
