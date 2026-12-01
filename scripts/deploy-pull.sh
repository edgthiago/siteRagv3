#!/usr/bin/env bash
# Roda na VPS (usuario deploy), disparado por systemd timer.
# Puxa a main do GitHub e publica site/ e server/. Nao precisa de porta SSH aberta.
set -euo pipefail
[ -f /etc/ragnaverse-deploy.env ] && source /etc/ragnaverse-deploy.env
REPO_DIR=${REPO_DIR:-/opt/ragnaverse}
SITE_PATH=${SITE_PATH:-/var/www/ragnaverse}
RATHENA_PATH=${RATHENA_PATH:-}
BRANCH=${BRANCH:-main}

exec 9>/tmp/ragnaverse-deploy.lock; flock -n 9 || exit 0
cd "$REPO_DIR"
git fetch -q origin "$BRANCH"
[ "$(git rev-parse HEAD)" = "$(git rev-parse "origin/$BRANCH")" ] && exit 0
git reset -q --hard "origin/$BRANCH"

rsync -a --delete --exclude 'config/local.php' --exclude '.env' site/ "$SITE_PATH/"
if [ -n "$RATHENA_PATH" ]; then
  for d in npc/custom conf/import db/import; do
    mkdir -p "$RATHENA_PATH/$d"
    rsync -a "server/$d/" "$RATHENA_PATH/$d/"
  done
fi
echo "deploy ok: $(git rev-parse --short HEAD)"
