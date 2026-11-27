#!/usr/bin/env bash
# Gera ragnaverse-fluxcp.zip (FluxCP + tema ragnaverse já configurado).
# Uso:  cd fluxcp && ./build-package.sh [subdominio.exemplo.com.br]
# Requer: git, zip, python3 (ou openssl) e acesso à internet.
set -euo pipefail
HOST="${1:-ragna.achadosdoethan.com.br}"
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="$(mktemp -d)"
OUT="$HERE/ragnaverse-fluxcp.zip"
trap 'rm -rf "$WORK"' EXIT

git clone --depth 1 https://github.com/rathena/FluxCP.git "$WORK/pkg"
rm -rf "$WORK/pkg/.git" "$WORK/pkg/.github"
cp -r "$HERE/themes/ragnaverse" "$WORK/pkg/themes/ragnaverse"

PW="$( (python3 -c 'import secrets;print(secrets.token_urlsafe(14))' 2>/dev/null) || openssl rand -base64 12 | tr '/+' '_-' )"
cd "$WORK/pkg"
sed -i.bak "s/'ServerAddress'\(\s*\)=> '[^']*'/'ServerAddress'\1=> '$HOST'/; s/'BaseURI'\(\s*\)=> '[^']*'/'BaseURI'\1=> ''/; s/'InstallerPassword'\(\s*\)=> '[^']*'/'InstallerPassword'\1=> '$PW'/; s/'ThemeName'\(\s*\)=> array([^)]*)/'ThemeName'\1=> array('ragnaverse', 'default')/; s/'DefaultLanguage'\(\s*\)=> '[^']*'/'DefaultLanguage'\1=> 'pt_br'/; s/'SiteTitle'\(\s*\)=> '[^']*'/'SiteTitle'\1=> 'RagnaVerse'/" config/application.php
sed -i.bak "s/'Password'\(\s*\)=> 'ragnarok'/'Password'\1=> 'TROQUE_ESTA_SENHA'/" config/servers.php
rm -f config/*.bak
printf 'display_errors=0\n' > .user.ini

sed "s/ragna.achadosdoethan.com.br/$HOST/g; s/\$PW/$PW/g" "$HERE/LEIA-ME-INSTALACAO.md" > LEIA-ME-INSTALACAO.md
rm -f "$OUT"; zip -qr "$OUT" .
echo "Pacote gerado: $OUT"
echo "Senha do instalador: $PW (também está no LEIA-ME-INSTALACAO.md dentro do zip)"
