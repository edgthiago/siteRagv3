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
