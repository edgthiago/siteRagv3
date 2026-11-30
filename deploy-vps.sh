#!/bin/bash
# Deploy enxuto na VPS: instala Docker/Git se faltar e sobe o site na porta 80.
set -euo pipefail

if ! command -v docker >/dev/null; then
  apt-get update && apt-get install -y docker.io docker-compose-v2 git
fi

cd "$(dirname "$0")"
docker compose -f docker-compose.vps.yml up -d
sleep 3
if curl -fsI http://localhost/ >/dev/null; then
  echo "OK: site no ar em http://$(curl -s ifconfig.me 2>/dev/null || echo SEU_IP)"
else
  echo "Falhou. Logs:"; docker compose -f docker-compose.vps.yml logs --tail=50; exit 1
fi
