# rAthena no Windows Server 2022 (sem Docker/WSL)

Procedimento usado na VPS. Nenhum segredo aqui: as senhas ficam em `C:\ragnaverse-secrets.txt` (fora do repo).

## Layout
- Codigo/binarios: `C:\rathena` (clone de github.com/rathena/rathena)
- NPCs do repo: junction `C:\rathena\npc\ragnaverse` -> `<repo>\server\npc` (ativos em `server/npc/ativos.txt`)
- Logs: `C:\rathena\logs`

## Build (pre-renovacao, PACKETVER 20220406)
1. `choco install visualstudio2022buildtools visualstudio2022-workload-vctools -y`
2. `choco install vcredist2012 -y` (o `pcre8.dll` do rAthena precisa do MSVCR110)
3. Em `C:\rathena\src\custom\defines_pre.hpp`:
   ```
   #define PRERE
   #define PACKETVER 20220406
   ```
4. Compilar a solucao inteira (as libs `common`/`ryml`/`httplib` so saem pela .sln), com pouco paralelismo:
   `MSBuild.exe rAthena.sln /p:Configuration=Release /p:Platform=x64 /m:2`
   Apos queda no meio do build, apague os `.exe` truncados e rode de novo (incremental).

## Banco
- Usuario `rathena` com acesso so a `ragnarok.*` (nunca root); importar `main.sql`, `logs.sql`, `web.sql`, `roulette_default_data.sql`.
- Trocar a senha da conta interna `s1` (id 1) no banco.
- `conf/import/{inter,char,map,login}_conf.txt` com IP publico e credenciais (nao versionar).

## Firewall
TCP 6900 (login), 6121 (char), 5121 (map). A 3306 NAO e aberta.

## Servicos (NSSM)
`RagnaVerse-RA-login` -> `RagnaVerse-RA-char` -> `RagnaVerse-RA-map`, todos `AppDirectory=C:\rathena`,
dependencia em cadeia a partir do servico `MySQL`, reinicio automatico, stdout/stderr em `C:\rathena\logs`.

## MariaDB
`C:\Program Files\MariaDB 13.1\data\my.ini` -> `bind-address=127.0.0.1` na secao `[mysqld]` (3306 so local). O root ja tem senha (em `C:\ragnaverse-secrets.txt`).
Reiniciar o servico `MySQL` derruba os 3 servicos `RagnaVerse-RA-*` (dependem dele): suba-os de novo.

## FluxCP (painel) em /fluxcp/
- `git clone https://github.com/rathena/FluxCP.git C:\fluxcp` (fora do repo; BaseURI = `fluxcp`).
- `config/application.php`: `ServerAddress` = IP publico, `InstallerPassword` aleatoria, timezone `America/Sao_Paulo`.
- `config/servers.php`: usuario `rathena` + senha do banco (segredos).
- Schemas: importar `data/schemas/{logindb,charmapdb}/*.sql` no banco e criar os marcadores em `data/logs/schemas/...` (como `fluxcp-import-schemas.sh`).
  Tres migracoes (`cp_redeemlog.20081001054354`, `cp_itemshop.20081109093448`, `cp_itemshop.20090104190020`) usam `CREATE PROCEDURE` sem `DELIMITER`
  e falham no cliente `mariadb`; aplique so os `ALTER TABLE` (ignorando erro 1060) e crie o marcador.
- Caddyfile (`C:\ragnaverse\Caddyfile`, fora do repo), dentro de `:80 { ... }`:
  ```
  redir /fluxcp /fluxcp/ 301
  handle /fluxcp/* {
      # strip_prefix roda antes do respond: caminhos ja sem /fluxcp
      @fluxinterno path /config/* /lib/* /modules/* /addons/* /lang/* /data/logs/* /data/tmp/* /data/itemshop/* /data/schemas/* /.* /*.md
      respond @fluxinterno 404
      uri strip_prefix /fluxcp
      root * C:/fluxcp
      php_fastcgi 127.0.0.1:9000 { try_files {path} {path}/index.php index.php }
      file_server
  }
  ```

## Dominio (onde ele aparece hoje)
Configuracao central: `js/site-config.js` (`siteUrl`, `contactEmail`) e `config/config.php` (`SERVER_URL`). O HTML estatico
precisa do endereco escrito nas meta tags, entao ao trocar de dominio altere tambem:
- **IP `177.155.199.116`** (URL do site): `canonical`, `og:url`, `og:image`, `twitter:image` e JSON-LD em `index.html` (9 linhas) e
  `canonical`/`og:url`/`og:image` em `404.html`, `doacoes.html`, `download.html`, `noticias.html`, `privacidade.html`, `termos.html`,
  `wiki.html`, `wiki-comandos.html`, `wiki-vip.html` (2 linhas cada); `login.html` e `cadastro.html` (1 cada);
  `sitemap.xml` (10 URLs); `robots.txt` (Sitemap); `config/config.php` (`SERVER_URL`); `js/site-config.js`.
- **`suporte@ragnaverse.com`** (mailto no rodape): `index.html`, `404.html`, `doacoes.html`, `download.html`, `noticias.html`,
  `privacidade.html`, `termos.html`, `wiki*.html`, `README.md`, `js/site-config.js`. O dominio `ragnaverse.com` NAO aponta para esta VPS.
- **`admin@ragnaverse.com`**: `api/notifications/index.php`. **`ragnaverse.com` / `ragnaverse.tech`**: `docker-compose.yml`,
  `ragnarok-vps/install-ssl.sh`, `ragnarok-vps/apply-all.sh` (scripts do Linux; nao usados no Windows).
- Fora do repo: `C:\ragnaverse\Caddyfile` (trocar `:80` pelo dominio e remover `auto_https off`) e, no FluxCP,
  `ServerAddress`/`BaseURL` e `ForceHTTPS => true` em `C:\fluxcp\config\application.php` (hoje `false`, pois so ha HTTP).

## API ao vivo (`/api/?endpoint=status` e `top`)
- Codigo: `includes/live.php` (+ `includes/jobs.php`); configuracao em `config/config.php`, bloco `live`.
- Dados de runtime FORA do repo, em `C:\ragnaverse\data` (`RAGNAVERSE_DATA`): `online-peak.json` (recorde) e `cache-*.json` (cache de 10 s).
- Rates: lidas de `C:\rathena\conf\battle\exp.conf`, `drops.conf` e `conf\import\battle_conf.txt` (`RATHENA_DIR`).
- O top 5 oculta contas da equipe (`live.hidden_groups`) e mostra so nome do personagem/guilda, classe e nivel.

## Fase 2 (site + FluxCP)
- `ragnarok-vps/install-flux-fase2.ps1` (com backup `*.pre-fase2` em `C:\fluxcp\backup-wiki\config` e `-Restaurar`): modulos `map` (Mapas),
  `mercado` (busca de itens a venda em vendings) e `drops` (Drops raros) + menus (Banco de dados > Mapas; grupo Mercado; Rankings > Drops raros; Roadmap).
  Mapas le `C:\rathena\npc\pre-re\scripts_monsters.conf` (so os spawns carregados) e `db\map_index.txt`; cache em `C:\fluxcp\data\tmp`.
- Roadmap: unico arquivo editavel `data/roadmap.json` (mes, titulo, descricao, status concluido/andamento/planejado), lido por `roadmap.html` e pelo bloco da home.
- API: `/api/?endpoint=drops&limit=5` (so personagem, item, monstro e data; equipe oculta).
- Log de drops: hoje `log_filter: 1` grava TODO item em `picklog`. `ragnarok-vps/enable-drop-log.ps1` (nao executado automaticamente) reduz a cartas + `mvplog`; exige reiniciar o map-server.
- Verificado no rAthena: `VIP_ENABLE` esta comentado em `src/config/core.hpp` => VIP inativo (os numeros de `player.conf` nao valem); `@vip` nao existe.
  Jogador comum (grupo 0, `conf/groups.yml`) so tem `@changedress` e `@resurrect`; os demais comandos da wiki sao do grupo 1 "Super Player".

## Fase 3 (site + FluxCP)
- `ragnarok-vps/install-flux-fase3.ps1` (backup `*.pre-fase3` em `C:\fluxcp\backup-wiki\fase3` e `-Restaurar`): servidor `FluxRO` -> `RagnaVerse`
  (`config\servers.php`, so o valor; as senhas do arquivo nao sao tocadas), menu admin e caixa de login em portugues, Re-Install e Doacoes ocultos, rodape em portugues.
- Os marcadores de schema do FluxCP vivem em `data\logs\schemas\<db>\<ServerName>\`: ao renomear o servidor o script copia os marcadores para o nome novo.
  Sem isso todas as paginas caem no instalador (Requirement Checks). Linhas de tabelas `cp_*` ja gravadas com o nome antigo (logs do painel, tickets) continuam com `FluxRO`.
- Menu admin: `Account`/`Character` viraram as chaves `AdminAccountLabel`/`AdminCharacterLabel` (as originais tambem rotulam o menu do jogador).
- Reativar Doacoes: remova o comentario `DOACOES` do menu nas paginas `.html`, restaure o bloco `DonationsLabel` (backup `application.php.pre-rankings`), `AcceptDonations => true`
  e o link em `themes\default\header.php` (procure `REATIVAR`). Reativar Re-Install: `REATIVAR Re-Install` em `config\application.php`.
- Passada final de traducao (mesmo `install-flux-fase3.ps1`, tabela `$Subs`): titulos e textos fixos de Quem esta online, Estatisticas de mapa, Rankings, Castelos, Lojas/Compradores,
  Banco de itens/monstros (Sim/Nao, "Nao esta a venda"), "Voltar", rodape e status do servidor. Cada arquivo tocado ganha backup `*.pre-fase3`; nomes de itens/monstros (dados do jogo) seguem em ingles.
- Passada logada (contas `teste` e `admin`, senhas em `C:\ragnaverse-secrets.txt`): submenus do painel, Conta, Historico, Tickets, Personagem (`view`/`prefs`), Loja de itens/carrinho/resgates e Doacoes
  em portugues pelo mesmo `install-flux-fase3.ps1`. Categorias de ticket (dados do banco) traduzidas em `js/flux-pt.js`. Cookie de sessao do FluxCP e emitido para `ServerAddress`
  (`177.155.199.116`), entao testes logados precisam usar esse endereco, nao `localhost`. Nao ha personagens no banco, entao `character/view` foi traduzido pelo codigo, sem teste visual.
- Creditos de doacao ocultos (submenu da conta: Transferir creditos/Historico/Carrinho; submenus `purchase` e `donate`; linha "Balanco de Credito" em `account\view.php`; saldo no `header.php`).
  Reativar: procure `REATIVAR creditos` em `config\application.php`, `themes\default\account\view.php` e `themes\default\header.php`. As paginas `purchase`/`donate` continuam acessiveis por URL (a de doacao mostra o aviso de fechada).

## Registro de mudancas (socio, sem Git)
- Guia: `ragnarok-vps/GUIA-MUDANCAS.md`. Atalhos em `ragnarok-vps/atalhos/` (copiar para a Area de Trabalho).
- `registrar-mudancas.ps1 -Antes`: copia `conf`, `npc` (sem entrar em junctions), `db`, `src` e `<repo>\server` para
  `C:\backups\mudancas\<data_hora>\antes\` + dump completo e de estrutura do banco `ragnarok` (senha de `conf\import\inter_conf.txt`).
- `-Depois`: `relatorio.txt` (criados/alterados/apagados, originais do rAthena fora de `import`/`custom`, tabelas novas/alteradas, `git status` do `C:\rathena`).
- `-Restaurar [-Somente <caminho>]`: volta os arquivos para a foto; a versao em uso vai para `removidos-na-restauracao\`. O banco nao e restaurado.
- `install-npcs.ps1`: versao Windows do `install-npcs.sh` (junction + bloco `BEGIN/END ragnaverse-npcs` em `npc\scripts_custom.conf`, backup `.ragnaverse.bak`, `-Restaurar`).
