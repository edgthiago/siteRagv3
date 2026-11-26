# 🎮 RagnaVerse - Servidor Premium de Ragnarok Online

[![Status](https://img.shields.io/badge/Status-Online-success)](https://ragnaverse.com)
[![Version](https://img.shields.io/badge/Version-1.0.0-blue)](https://github.com/ragnaverse/website)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

## 🌟 Sobre o Projeto

O **RagnaVerse** é um site premium para servidor de Ragnarok Online, desenvolvido com foco em:

- ✨ **Visual moderno** com glassmorphism e gradientes premium
- 📱 **100% responsivo** para todos os dispositivos
- ⚡ **Performance otimizada** com cache inteligente e PWA
- 🔒 **Segurança total** com proteção CSRF e sanitização
- 🔧 **Integração completa** com FluxCP e rAthena
- 🎯 **SEO otimizado** para máxima visibilidade

## 🚀 Deploy Rápido

### Pré-requisitos

- Docker & Docker Compose
- Domínio configurado (opcional)
- Servidor com pelo menos 2GB RAM

### 1. Clone o Repositório

```bash
git clone https://github.com/ragnaverse/website.git
cd website
```

### 2. Configure o Ambiente

```bash
# Copie e edite o arquivo de configuração
cp env.example .env
nano .env
```

### 3. Execute o Deploy

```bash
# Torne o script executável
chmod +x deploy.sh

# Execute o deploy automático
./deploy.sh
```

### 4. Acesse o Site

- **Website**: http://localhost
- **API**: http://localhost/api/?endpoint=status
- **Logs**: `docker-compose logs -f`

## 📁 Estrutura do Projeto

```
siteRagv2/
├── api/                    # API REST para dados dinâmicos
├── assets/                 # Imagens, ícones e media
├── config/                 # Configurações PHP/rAthena
├── css/                    # Estilos otimizados
├── includes/               # Classes PHP de integração
├── js/                     # JavaScript moderno
├── backups/                # Backups automáticos
├── ssl/                    # Certificados SSL
├── fluxcp/themes/ragnaverse # Tema FluxCP (header, footer, main/, css, js, img)
├── docker-compose.yml      # Orquestração de containers
├── Dockerfile             # Imagem customizada
└── deploy.sh              # Script de deploy automático
```

## 🔧 Configuração

### Banco de Dados

O projeto se integra automaticamente com bancos rAthena padrão:

```sql
-- Tabelas principais utilizadas
login           # Contas de usuário
char            # Personagens
guild           # Guilds/Clãs
website_news    # Notícias (criada automaticamente)
```

### FluxCP Integration

1. Copie `fluxcp/themes/ragnaverse/` para `<FluxCP>/themes/ragnaverse/`
2. Em `config/application.php` do FluxCP: `'ThemeName' => array('default', 'ragnaverse')`
3. Ajuste as URLs na configuração

### API Endpoints

- `/api/?endpoint=status` - Status do servidor
- `/api/?endpoint=ranking&type=level` - Ranking por level
- `/api/?endpoint=news` - Últimas notícias
- `/api/?endpoint=online-count` - Contagem de players

## 🎨 Personalização

### Cores e Temas

Edite as variáveis CSS em `css/style.css`:

```css
:root {
    --primary-gold: #ffd700;
    --primary-blue: #00fff7;
    --primary-purple: #ff4ff7;
    --background-dark: #181828;
}
```

### Conteúdo

- **Logo**: Substitua `assets/logo.png`
- **Banners**: Atualize `assets/banner*.jpg`
- **Ícones**: Modifique `assets/icon-*.png`

### Eventos

Edite os timers em `index.html`:

```html
<span class="timer" data-date="2025-08-01T20:00:00-03:00">00:00:00</span>
```

## 🔒 Segurança

### Configurações Recomendadas

1. **SSL/HTTPS obrigatório**
2. **Firewall configurado** (portas 80, 443, 3306)
3. **Backup automático** diário
4. **Senhas fortes** para todas as contas
5. **Rate limiting** na API

### Hardening

```bash
# Configurar firewall
ufw allow 80
ufw allow 443
ufw enable

# Configurar fail2ban
apt install fail2ban
systemctl enable fail2ban
```

## 📊 Monitoramento

### Health Checks

```bash
# Verificar status dos containers
docker-compose ps

# Logs em tempo real
docker-compose logs -f web

# Verificar API
curl http://localhost/api/?endpoint=status
```

### Métricas

- **Players online**: Atualizado a cada minuto
- **Performance**: Service Worker + Cache
- **Uptime**: Health checks automáticos

## 🛠️ Comandos Úteis

```bash
# Parar todos os serviços
docker-compose down

# Rebuild completo
docker-compose build --no-cache && docker-compose up -d

# Backup manual do banco
docker exec ragnaverse-db mysqldump -u root -p ragnarok > backup.sql

# Limpar logs antigos
docker system prune -f

# Atualizar apenas o site (sem rebuild)
docker-compose restart web
```

## 🚨 Troubleshooting

### Problemas Comuns

**1. Erro de conexão com banco**
```bash
# Verificar se MySQL está rodando
docker-compose ps db

# Ver logs do banco
docker-compose logs db
```

**2. API não responde**
```bash
# Verificar permissões
docker exec ragnaverse-web ls -la /var/www/html/api/

# Testar diretamente
docker exec ragnaverse-web curl localhost/api/?endpoint=status
```

**3. Site lento**
```bash
# Verificar recursos
docker stats

# Otimizar banco
docker exec ragnaverse-db mysql -u root -p -e "OPTIMIZE TABLE ragnarok.char;"
```

## 📈 Performance

### Otimizações Implementadas

- ⚡ **Service Worker** para cache offline
- 🗜️ **Compressão GZIP** automática
- 📦 **Lazy loading** de imagens
- 🎯 **Preload** de recursos críticos
- 💾 **Redis** para cache de sessões
- 🔄 **API cache** inteligente (1min)

### Benchmarks

- **PageSpeed**: 95+ (Mobile/Desktop)
- **Time to First Byte**: < 200ms
- **Largest Contentful Paint**: < 1.5s

## 🤝 Contribuindo

1. Fork o projeto
2. Crie uma branch (`git checkout -b feature/nova-feature`)
3. Commit suas mudanças (`git commit -am 'Add: nova feature'`)
4. Push para a branch (`git push origin feature/nova-feature`)
5. Abra um Pull Request

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.

## 🆘 Suporte

- 📧 **Email**: suporte@ragnaverse.com
- 💬 **Discord**: [Servidor Oficial](https://discord.gg/ragnaverse)
- 🐛 **Issues**: [GitHub Issues](https://github.com/ragnaverse/website/issues)

---

⭐ **Gostou do projeto? Dê uma estrela no GitHub!**

🎮 **RagnaVerse - O futuro dos servidores de Ragnarok Online**
