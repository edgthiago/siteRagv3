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
