#!/usr/bin/env bash
# Sobe o FluxCP + MariaDB dentro do Codespace e ajusta o endereço público.
set -e
cd "$(dirname "$0")/../fluxcp/dev"
if [ -n "${CODESPACE_NAME:-}" ]; then
  export SERVER_ADDRESS="${CODESPACE_NAME}-8081.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
  export FORCE_HTTPS=true
fi
docker compose up --build -d
echo ""
echo "Subindo o site... na primeira vez leva alguns minutos."
echo "Acompanhe com:  docker compose -f fluxcp/dev/docker-compose.yml logs -f web"
echo "Depois abra a aba PORTAS e clique no endereço da porta 8081."
