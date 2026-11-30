#!/bin/bash

# RagnaVerse - Script de Deploy Automatizado
# Versão: 1.0.0
# Data: $(date +%Y-%m-%d)

set -e

echo "🚀 Iniciando deploy do RagnaVerse..."
echo "================================================"

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Funções auxiliares
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Verificar se Docker está instalado
if ! command -v docker &> /dev/null; then
    log_error "Docker não está instalado!"
    exit 1
fi

if docker compose version &> /dev/null; then
    DC="docker compose"
elif command -v $DC &> /dev/null; then
    DC="docker-compose"
else
    log_error "Docker Compose não está instalado!"
    exit 1
fi

# Verificar arquivo .env
if [ ! -f .env ]; then
    log_warning "Arquivo .env não encontrado. Criando exemplo..."
    cat > .env << EOF
# Configurações do Banco de Dados
DB_PASSWORD=$(openssl rand -hex 16)
MYSQL_ROOT_PASSWORD=$(openssl rand -hex 16)

# Redis
REDIS_PASSWORD=$(openssl rand -hex 16)

# API
API_KEY=$(openssl rand -hex 32)

# Backup
BACKUP_RETENTION_DAYS=30
EOF
    chmod 600 .env
    log_success ".env criado com senhas aleatórias (chmod 600). Continuando..."
fi

# Carregar variáveis de ambiente
source .env

log_info "Verificando estrutura de diretórios..."

# Criar diretórios necessários
mkdir -p logs backups uploads sql

log_info "Fazendo backup do banco atual (se existir)..."

# Backup do banco atual
if docker ps | grep -q ragnaverse-db; then
    BACKUP_FILE="backups/backup_$(date +%Y%m%d_%H%M%S).sql"
    docker exec ragnaverse-db sh -c 'mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" ragnarok' > ${BACKUP_FILE} 2>/dev/null || true
    if [ -f ${BACKUP_FILE} ]; then
        log_success "Backup criado: ${BACKUP_FILE}"
    fi
fi

log_info "Construindo containers..."

# Build e deploy
$DC down --remove-orphans
$DC build --no-cache
$DC up -d

log_info "Aguardando serviços ficarem online..."

# Aguardar serviços
sleep 20

# Verificar se serviços estão rodando
if $DC ps | grep -q "Up"; then
    log_success "Containers iniciados com sucesso!"
else
    log_error "Erro ao iniciar containers"
    $DC logs
    exit 1
fi

log_info "Testando conectividade..."

# Testar API
if curl -f http://127.0.0.1:8081/api/?endpoint=status &> /dev/null; then
    log_success "API funcionando corretamente"
else
    log_warning "API não está respondendo ainda. Isso é normal na primeira execução."
fi

log_info "Configurando permissões finais..."

# Ajustar permissões
docker exec ragnaverse-web chown -R www-data:www-data /var/www/html/uploads
docker exec ragnaverse-web chmod -R 755 /var/www/html/uploads

log_info "Limpando arquivos temporários..."

# Limpar imagens antigas do Docker
docker image prune -f

log_success "🎉 Deploy concluído com sucesso!"
echo "================================================"
echo "📊 Status dos serviços:"
$DC ps

echo ""
echo "🌐 URLs de acesso:"
echo "   Local (VPS): http://127.0.0.1:8081"
echo "   Público:     https://ragnaverse.tech (após Nginx + SSL)"

echo ""
echo "🔧 Comandos úteis:"
echo "   Ver logs: $DC logs -f"
echo "   Parar: $DC down"
echo "   Rebuild: $DC build --no-cache"

echo ""
echo "📝 Próximos passos:"
echo "   1. cp deploy/nginx-ragnaverse.tech.conf /etc/nginx/sites-available/ragnaverse.tech"
echo "      ln -s /etc/nginx/sites-available/ragnaverse.tech /etc/nginx/sites-enabled/ && nginx -t && systemctl reload nginx"
echo "   2. certbot --nginx -d ragnaverse.tech -d www.ragnaverse.tech"
echo "   3. Instalar o FluxCP e configurar backup automático"

log_success "Deploy finalizado! 🚀"
