# Notas do projeto RagnaVerse + FluxCP (para continuar em outra conversa)

Repositório: `edgthiago/siteRagv3` · branch de trabalho: `ccr-afab7ea7-qcxxur` (não há PR aberto).
Idioma com o usuário: português do Brasil. O usuário costuma estar no celular ou num notebook fraco (não consegue instalar Docker).

## Objetivo
Site de um servidor de Ragnarok Online usando o painel **FluxCP** (rAthena), com tema próprio `ragnaverse`, visual limpo (referências: HoneyRO, Hero Saga, ReClassic). Só o **site** por enquanto; sem VPS nem servidor de jogo. O usuário tem o domínio `achadosdoethan.com.br` no Cloudflare (sugestão: subdomínio `ragna.`).

## Onde está o quê (`fluxcp/`)
- `themes/ragnaverse/` — o tema. `manifest.php` faz herdar o tema `default` (essencial: sem ele aparecem avisos de include). Telas próprias: `main/index.php` (home), `account/{login,create,view}`, `character/view`, `guild/view`, `ranking/character`, `news/index`, `donate/index`, `purchase/{index,cart,checkout,pending}`, `itemshop/{add,edit}`, `ipban/{add,edit}`, `main/submenu.php` (rótulos traduzidos). CSS: `css/clean.css` (layout/home) e `css/flux-compat.css` (páginas internas).
- `themes/ragnaverse/server.php` — conteúdo da home (tipo, taxas, nível, episódio, slogan, diferenciais, evento, links Wiki/Votar/Discord, downloads). `donation.php` — PIX/PagSeguro/PayPal/Discord. `pages/downloads.php` — página de download.
- `dev/` — ambiente Docker (FluxCP + MariaDB): `docker-compose.yml`, `Dockerfile` (baixa FluxCP e SQL do rAthena por curl), `entrypoint.sh` (importa SQL, configura FluxCP), `README.md`.
- `build-package.sh` — gera `ragnaverse-fluxcp.zip` (FluxCP + tema + config + senha do instalador aleatória + `LEIA-ME-INSTALACAO.md`).
- `LEIA-ME-INSTALACAO.md` — guia para subir numa hospedagem com PHP + MySQL.

## Como rodar para ver (sem instalar nada): GitHub Codespaces
Codespace do usuário: "solid succotash" (apagar/parar o outro, "organic space computing-machine"). No terminal:
```
cd /workspaces/siteRagv3 && git pull
cd fluxcp/dev
export SERVER_ADDRESS="${CODESPACE_NAME}-8081.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
export FORCE_HTTPS=true
docker compose up -d          # --build só se Dockerfile/entrypoint mudaram
```
Abrir a porta 8081 (aba Portas). Instalador: `/?module=install`, senha `dev`, usuário/senha do banco `ragnarok`/`ragnarok`. O tema é montado por volume, então `git pull` + Ctrl+F5 basta para mudanças no tema. Para virar admin: `UPDATE login SET group_id=99 WHERE userid='...'` (via `docker compose exec db mariadb -uragnarok -pragnarok ragnarok -e "..."`).

## Lições aprendidas (não repetir os erros)
- Tema precisa de `manifest.php` com `inherit => default`; senão views/arquivos não achados geram warnings.
- Banco precisa dos SQL do rAthena: `main`, `logs`, **`item_db*`, `mob_db*`, `mob_skill_db*`** (sem eles "Minha conta" quebra).
- Cliente `mariadb` novo exige SSL: usar `--skip-ssl` no entrypoint.
- No Dockerfile, `git clone` falhou no Codespace; usar `curl`. `.devcontainer` customizado quebrou o Codespace (removido).
- Acessar sempre por `localhost` (local) ou pelo endereço do Codespace: o cookie de sessão usa o domínio de `ServerAddress`.
- PHP 8.x gera deprecações do próprio FluxCP: `display_errors=Off` no Docker e `.user.ini` no pacote.
- Ao testar, procurar `<b>Warning</b>` (formato HTML), não `Warning:`.

## Pendências / precisa do usuário
- Taxas, nível máximo, episódio, diferenciais e slogan reais (hoje são provisórios em `server.php`).
- Links de download do client; URLs de PagSeguro, PayPal, Discord, Wiki, Votar.
- Logo/cores definitivos (hoje: brasão gerado + dourado `#e5bc51` sobre `#0d0b17`); imagens são arte do universo Ragnarok (risco de marca da Gravity, usuário ciente).
- Escolher hospedagem (VPS ou compartilhada com PHP+MySQL) e configurar Cloudflare (DNS do subdomínio, SSL Full). Subir o pacote `.zip`.
- Testar de verdade no Codespace: compra na loja (créditos), doações, telas de admin.
- Telas ainda no tema padrão (com cores do tema): histórico, info do servidor e a maioria das telas de admin.
- Possíveis extras (precisam de definição do usuário): wiki/classes, Battle Pass/temporadas, contagem regressiva do evento.
