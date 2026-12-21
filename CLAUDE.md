# RagnaVerse — contexto do projeto (leia antes de agir)

Site + painel + servidor de jogo de um servidor privado de **Ragnarok Online PRÉ-RENOVAÇÃO 99/70**
(cliente `PACKETVER 20220406`). Hoje só o dono e um sócio jogam. Idioma: **português**; explique cada passo.

## Onde roda
- **VPS Windows Server 2022** (HeavyHost, KVM, 4 GB RAM, 50 GB). IP público `177.155.199.116`. Sem Docker, sem WSL.
- Licença: edição *Evaluation* com `slmgr.vbs -rearm` aplicado em 02/12/2026 (180 dias). **Reaplicar o rearm ou licenciar antes de ~maio/2027**, senão a VPS volta a reiniciar a cada hora.
- Serviços (NSSM, iniciam sozinhos): `RagnaVerse-Caddy`, `RagnaVerse-PHP`, `-PHP-2`, `-PHP-3`, `-PHP-4` (4 php-cgi em 127.0.0.1:9000 a 9003, o Caddy reparte os pedidos; 13/12/2026), `RagnaVerse-RA-login`, `RagnaVerse-RA-char`, `RagnaVerse-RA-map`, MariaDB.
- Caddy endurecido (13/12/2026; backups `C:\ragnaverse\Caddyfile.bak-seguranca-20261213` e `.bak-antes-robos-20261213`): pastas internas do repo (`/docs`, `/tools`, `/.claude`, `*.md`...) dão 404; cabeçalhos HSTS/nosniff/SAMEORIGIN/Referrer-Policy; cache de 7 dias em `/assets/*` (imagem trocada com o mesmo nome demora até 7 dias para quem já visitou: preferir nome novo); robôs de IA levam 403 em `/fluxcp/` (também no `robots.txt`).
- Portas abertas: 80/443 (site), 6900/6121/5121 (jogo). **3306 (banco) e 3389 (RDP) não devem ficar públicas** (RDP ainda está aberto: restringir aos IPs dos donos no Firewall HeavyHost).
- Caminhos na VPS: repo `C:\Users\Administrator\siteRagv3`; rAthena `C:\rathena`; FluxCP `C:\fluxcp` (clone separado, **tem senhas, nunca vai pro Git**); Caddyfile `C:\ragnaverse\Caddyfile` (fora do repo); segredos `C:\ragnaverse-secrets.txt`; backups `C:\backups`; cliente `C:\ragnaverse-client`.
- Detalhes técnicos e histórico das fases: `ragnarok-vps/windows-rathena.md`.

## Arquitetura
- **Site estático** (`index.html`, `css/v2.css`, `js/v2.js`, `js/site-config.js`, PWA `sw.js` — incrementar `CACHE_NAME` ao mudar assets) + **API PHP** em `api/` (`/api/?endpoint=status|top|drops`) lendo o banco `ragnarok`.
- **FluxCP** em `/fluxcp/` com tema do RagnaVerse e módulos extras (Wiki, Rankings, Mapas, Mercado, Drops raros) instalados por scripts PowerShell em `ragnarok-vps/` (`install-flux-*.ps1`, todos com backup e `-Restaurar`).
- `data/roadmap.json` alimenta `roadmap.html` e o bloco da home (único arquivo a editar).
- Scripts `*.sh` em `ragnarok-vps/` são do plano antigo (Ubuntu): servem só de referência; na VPS use os `.ps1`.

## Regras (importantes)
1. **Nunca** commitar senhas, `conf\import`, `config\` do FluxCP, `.env`, dumps de banco ou zips de backup. Mascarar qualquer senha que apareça na saída do terminal.
2. Trabalhar em **branch nova a partir da `main`** e abrir PR. Não fazer push direto na `main`. **Merge automático (decisão do dono, 13/12/2026):** quando a checagem "verificar" do PR ficar verde, o próprio Claude faz o merge (`gh api -X PUT repos/edgthiago/siteRagv3/pulls/<n>/merge -f merge_method=merge`), sem esperar o dono. Exceções (abrir PR e **perguntar** antes do merge): ligar no `ativos.txt` um NPC que ainda não foi testado, mudar rates/regras/preços, apagar páginas ou dados, e PRs abertos por outras pessoas (#19, #20, #28 e outros antigos).
3. Fazer **backup antes de sobrescrever** arquivos do FluxCP/rAthena; gerar novo zip em `C:\backups` depois de mudanças grandes.
4. **Manter o visual atual** do site (escuro, azul-marinho/laranja). Só corrigir conteúdo e acrescentar blocos no mesmo estilo.
5. **Honestidade no conteúdo**: o site só pode prometer o que o servidor realmente tem. **VIP existe desde 03/12/2026** e **eventos automáticos também** (ver seções VIP e Eventos). Hoje **não existem**: doações em dinheiro (rotas escondidas; RagPay não instalado), evento PvP (`evento_pvp` desligado), Discord (sem link). Rates reais (decididas pelo dono em 14/12/2026, em `C:\rathena\conf\import\battle_conf.txt`): EXP base/classe 50x, drop 20x (monstros comuns e MVP), carta ~0,5% (MVP ~0,1%, teto 5%). Antes eram 1000x/1000x com drop 10000x. O site lê as rates ao vivo dessa configuração.
6. Avisar antes de reiniciar serviços do jogo (derruba os jogadores). Reiniciar só o necessário.
7. Testes logados no FluxCP usam `https://achadosdoethan.com.br/...` (o cookie é emitido para o domínio e só vai por HTTPS; por IP ou `localhost` as páginas abrem, mas o login não funciona).
8. Decisão do dono: **a senha da conta GM `iori` fica como está** por ora. Não trocar sem pedido; lembrar de trocar antes de divulgar o servidor.

## Estado (02/12/2026)
Feito e na `main`: servidor rAthena compilado e rodando; FluxCP traduzido e com tema; rankings; banco de itens/monstros/mapas; mercado; drops raros (log reduzido a cartas + MVP, precisa do restart do map-server para valer); roadmap; wiki corrigida; números ao vivo e top 5 na home.

## VIP (03/12/2026)
- `VIP_ENABLE` ligado em `C:\rathena-ebg\src\config\core.hpp` (commit local na branch `ebg`); os `.exe` de login/char/map do `C:\rathena` vêm de lá.
- Jogador vira VIP com **Ticket VIP da Loja de Cash** (itens oficiais 23209/23213/23207 = 1/7/30 dias; 1.000/5.000/15.000 de cash). O dono credita cash com `@cash`. Bônus: `player.conf` (`vip_*`).
- Sala VIP em `quiz_02` (Porteiro VIP em Prontera 145,194; comando `@salavip`; o `@vip` nativo continua sendo dos GMs).
- Instalador: `ragnarok-vps/install-vip.ps1` (backup + `-Restaurar`). Scripts adaptados de terceiros ficam **fora do repo** em `C:\ragnaverse\npcs\vip`.

## Eventos (03/12/2026)
- Agenda única em `eventos_agenda.txt` (os scripts dos eventos não têm horário próprio; label `OnIniciar`). Sem eventos durante WoE.
  12:00/22:00 Poring Premiado · 12:30/22:30 Dice · 13:00/23:00 Corrida dos Porings · 13:30/23:30 Sortudo · 14:00/18:00 Corrida Maluca · 14:30/18:30 Poring Bomba · 15:00/19:30 Tarô · 15:30 Arena de Caça · 19:00 Devil Square.
- Prêmio comum: Poring Coin, trocada na Loja de Eventos (barter `Shop_Eventos`). Entrada: NPC Sala de Eventos (Prontera) → `sec_in02`; `@eventos`, `@eventos ir`; GM: `@eventos iniciar <nome>`.
- `quiz_02` é dividido: Sala VIP (y≥330), Sortudo (área 20–90 × 40–90), Poring Bomba (48–71 × 334–357, antiga Sala 7 de MVP do VIP).
- Scripts adaptados fora do repo: `C:\ragnaverse\npcs\eventos`, gerados por `C:\ragnaverse\npcs\gerar-eventos.ps1` a partir da pasta `npcs` da Área de Trabalho. Instalador: `ragnarok-vps/install-eventos.ps1`.
- Corrida Maluca usa as armadilhas oficiais de `npc/other/turbo_track.txt` (a cópia do pacote estourava o limite de NPCs do mapa).

## Pendências
1. **Cliente do jogo** (bloqueio para jogar). O dono tem um zip `iRO-Client-Oct-10-2026`. Falta: ver a data dos `.exe`, checar o PACKETVER máximo suportado pelo rAthena em `C:\rathena\src` e, se necessário, rodar `C:\ragnaverse-client\recompilar-packetver.ps1 -Data AAAAMMDD`. Clientes oficiais costumam exigir `.exe` ajustado e `clientinfo.xml` próprio (modelo em `C:\ragnaverse-client`). Não baixar clientes de fontes não oficiais.
   **Jogar no navegador (teste, 09/12/2026):** roBrowserLegacy + wsproxy em `/jogar/` com senha, fora do menu. Guia `docs/jogar-no-navegador.md`, instalador `ragnarok-vps/install-robrowser.ps1` (sem argumento só faz diagnóstico). Provável bloqueio: ofuscação de pacotes ligada no rAthena (desligar = recompilar + reiniciar o jogo + `.exe` também sem ofuscação; decidir junto com o cliente). O site não promete jogar no navegador até o teste passar.
2. Esconder créditos de doação nos menus da conta e da loja do FluxCP (comentário para reativar).
3. Confirmar que o log de drops (`enable-drop-log.ps1`) foi aplicado e o map-server reiniciado; gerar novo backup e **copiar o zip para o PC do dono**.
4. Restringir o RDP (3389) por IP no Firewall HeavyHost; trocar a senha do Administrator do Windows (ainda é a do painel).
5. Domínio: `achadosdoethan.com.br` (Cloudflare; registros A de `@` e `www` para 177.155.199.116, **nuvem cinza**, senão o jogo não passa). **HTTPS no ar desde 06/12/2026**: `Caddyfile` atende o domínio, o `www` e `http://177.155.199.116`; FluxCP com `ServerAddress` = domínio e `ForceHTTPS` = true (backups: `*.bak-dominio` ao lado de cada arquivo). O cliente do jogo continua apontando para o IP.
   Menu agrupado, `servidor.html` e URLs do domínio estão na `main`; a pasta da VPS está na `main` desde 06/12/2026 (a `mvp-timer` ficou contida nela). O menu é repetido em cada `.html`: página nova precisa entrar em **todos**. **Não fazer `git checkout` de outra branch em `C:\Users\Administrator\siteRagv3` (o auto-deploy so atualiza na `main`)**: a pasta é a raiz do site e `server\npc` é a pasta de NPCs do rAthena (junction `C:\rathena\npc\ragnaverse`). E-mail `suporte@ragnaverse.com` ainda é de domínio inexistente (removido do site).
8. **Decisões do dono adiadas (site):** (a) regras do servidor: rascunho em `docs/regras-rascunho.md`, faltam decidir multi-conta (4), devolução em golpes (6) e recurso de punição (9), e confirmar a regra do `@afk` (3); (b) **canal de suporte**: nenhum publicado de propósito; quando houver domínio definitivo (e-mails), Discord e WhatsApp, atualizar `servidor.html` ("Problemas comuns"), o rodapé e `js/site-config.js` (`contactEmail`); (c) trocar de domínio quando o definitivo existir (o provisório é `achadosdoethan.com.br`); (d) link do cliente em `js/v2.js` (`CLIENT_URL`/`CLIENT_HASH`); (e) incluir em "O que mudou" (`noticias.html`) os NPCs novos (Healer, Ranking de MVP, ROTD, Cronômetro de MVP, Caixas Premium) depois de confirmar que o map-server os carregou. Relatório de referência do RagnaUp: seção "Ideias" do Lote 2/3 (selos de status, FAQ por sintoma, regras, menu com descrição).
6. Fase 4 (só quando houver eventos/jogadores): contagem regressiva de WoE, roleta, votação em top-lists.
7. **BG do servidor antigo (Extended Battleground, 03/12/2026): instalada.** Os 8 modos estão no jogo e no site
   (wiki e ranking), todos testados em dupla. O pacote é de
   terceiros e **não vai para o GitHub** (fica em `C:\ragnaverse\ebg`; C++ em `C:\rathena-ebg`, branch local `ebg`).
   Tudo em `docs/bg-antiga.md` (instalar, voltar, o que mudou) e `docs/bg-antiga-cliente.md` (resnametable).
   Site: wiki "Battleground" e Rankings > Battleground (`install-flux-bg.ps1 -Modos ...`: só modos testados).
   Sala da BG traduzida; Erundek aceita War Badge (5 por Bravery/Valor). Log de zeny ligado (`enable-drop-log.ps1`).
   Fase 4 (skills dentro da BG: buffs de área no time, skills de guilda do líder, estatísticas) no ar desde
   03/12/2026. Falta: `MinPlayers: 1` por time (subir quando houver público). Erros de script ficam no `map-server.err.log`. Contas GM não aparecem nos rankings
   (decisão do dono: deixar assim).
   Os demais sistemas do servidor antigo vêm depois (inventário: `ragnarok-vps/inventario-servidor-antigo.ps1`).

9. **Sistemas "idle" (21/12/2026, pedido do dono):** `dormir.txt` (EXP offline, 10% da barra por hora, máx. 8 h), `pracas.txt` (Praças de EXP/Zeny) e `caca_auto.txt` (`@cacar`) estão no repo **desligados e sem teste**. Valores confirmados pelo dono em 21/12/2026 (praças: 20% da barra/h, 500z/min, 120 min/dia; caça: 120 min/dia; VIP +10% nos dois); falta o teste no jogo, roteiro em `docs/teste-idle.md`. No site aparecem no roadmap como "planejado" e na página `idle.html` (aviso "Em breve", `noindex`, fora do sitemap; no menu Guia desde 21/12/2026 a pedido do dono, e link em `servidor.html`): ao ligar, tirar o aviso e o `noindex`, e atualizar a página se os valores mudarem. RMT: adiado pelo dono. Navegador/celular: falta só fazer o roteiro de teste de `docs/jogar-no-navegador.md`.
10. **Loja dos Pontos, Mapas de EXP e Legado da conta (21/12/2026, pedido do dono):** `loja_pontos.txt`, `mapas_exp.txt` e `legado.txt` estão no repo **desligados e sem teste**; preços e bônus confirmados pelo dono em 21/12/2026 (estão no cabeçalho de cada script); falta o teste no jogo. Roteiro: `docs/teste-loja-mapas-legado.md`. No site: roadmap como "planejado" e página `pontos-mapas-legado.html` (aviso "Em breve", `noindex`, fora do sitemap; no menu Guia e em cartão na home desde 21/12/2026 a pedido do dono, e link em `servidor.html`); ao ligar, tirar o aviso e o `noindex`.

## Atalhos do dono na VPS (Área de Trabalho)
Dois atalhos `.bat` abrem o Claude Code na pasta do repo: um com `claude --continue` (continuar a conversa) e outro com `claude` (nova conversa).
Para prompts longos no Claude Code da VPS: gravar o texto num arquivo e pedir "leia o arquivo X e execute".

## Deploy automatico do site (fluxo normal, sem Claude na VPS)
`ragnarok-vps/auto-deploy.ps1` (tarefa agendada `RagnaVerse-AutoDeploy`, a cada 5 min, instalada com `-Instalar`): atualiza a pasta do site a partir da `main` do GitHub, **so** com fast-forward, so se a pasta estiver na `main` e limpa, e **nunca reinicia servico**. Log em `C:\ragnaverse\auto-deploy.log`. Se `server\npc` mudar, cria `C:\ragnaverse\npcs-mudaram.txt` (precisa de `@reloadscript` ou restart do map-server, decisao do dono).
Fluxo: pedir aqui -> o Claude do GitHub faz a branch, abre PR e faz o merge quando a checagem fica verde (regra 2) -> a VPS atualiza sozinha. O Claude da VPS fica para infraestrutura (servicos, rAthena, FluxCP, firewall), nao para publicar o site. Mudancas feitas direto na VPS (sem Git) travam o auto-deploy (pasta suja): commitar antes.

## Fluxo de trabalho seguro (regras)
1. **Cada coisa viaja em um so sentido.** Site: GitHub -> VPS (so pelo auto-deploy, ninguem edita o site na VPS). Jogo/NPCs: feitos na VPS (Claude da VPS/socio, com `registrar-mudancas.ps1`) e, se forem para o Git, vao para uma branch `vps/AAAA-MM-DD`, **nunca commit na `main` local da VPS** (a historia divergiria e o auto-deploy para).
2. **Nada entra na `main` sem PR e sem a checagem verde** (`tools/verificar-site.py`, rodada pelo GitHub Actions em cada PR: links, ancoras, menu igual em todas as paginas, JS, arquivos sensiveis). Rodar antes de abrir PR: `python3 tools/verificar-site.py`. Para mudar o site, seguir a skill `.claude/skills/publicar-site` (branch, `CACHE_NAME`, menu, sitemap, segredos e o que fica para a VPS; o `scripts/checar.py` dela roda tudo isso e o verificar-site).
3. **Todo deploy tem rede de seguranca:** o auto-deploy testa o site depois de atualizar e volta sozinho para o commit anterior se falhar (`git reset --keep`).
4. **O jogo nunca e reiniciado automaticamente.** NPCs novos: `@reloadscript` ou restart do map-server, decisao do dono (aviso em `C:\ragnaverse\npcs-mudaram.txt`).
5. **No GitHub** (Settings > Branches, já ligado): exigir PR e a checagem "verificar" na `main`. É isso que segura o merge automático: PR com checagem vermelha não entra.
6. **Branches `vps/...`:** o `gh` da VPS não tem login, então o Claude da VPS só faz push da branch. O dono avisa o Claude do GitHub, que abre o PR e faz o merge (regra 2).

## Mudanças feitas pelo sócio (sem Git)
O sócio mexe direto na VPS. Fluxo e regras em `ragnarok-vps/GUIA-MUDANCAS.md`: atalhos em `ragnarok-vps/atalhos/`
(`registrar-mudancas.ps1 -Antes/-Depois/-Restaurar` e `install-npcs.ps1`). Fotos e relatórios em `C:\backups\mudancas\<data_hora>\`,
anotações em `C:\ragnaverse\MUDANCAS.txt`. Ao registrar no GitHub: commitar só `server\`, resumir em `server/MUDANCAS.md`, nunca `conf\import`.
