# Tarefa para o Claude da VPS: trazer a BG do servidor antigo

> Como usar: na VPS, abra "Iracema - Nova conversa" e escreva
> **"Leia o arquivo docs/tarefa-vps-bg-antiga.md e execute a Etapa 1."**
> Informe também a pasta do servidor antigo (ex.: `C:\Users\Administrator\Desktop\servidor-antigo`).

## Contexto

- O dono tinha um servidor antigo (outro emulador/versão) usado por meses, com uma **Battleground própria, diferente da
  nativa do rAthena e bem mais completa**. Ela é a prioridade. O resto dos sistemas do servidor antigo vem depois.
- Decisão do dono: trazer **só sistemas, eventos e mecânicas**. **Nenhum dado de jogador** (contas, personagens,
  guildas, itens, rankings antigos). Tabelas que a BG precisar são criadas **vazias**.
- O RagnaVerse continua no **rAthena atual** (`C:\rathena`, pré-renovação, `PACKETVER 20220406`), a menos que a análise
  mostre que portar é inviável. Nesse caso, pare e apresente ao dono os custos de trocar de emulador antes de qualquer coisa
  (cliente, site/API, FluxCP e rankings dependem do banco do rAthena atual).
- Já existe a BG nativa (Tierra, Flavius, KVM) ajustada por `ragnarok-vps/install-bg.ps1` (ver `docs/battleground.md`).
  A BG antiga pode usar os mesmos mapas `bat_*`, NPCs ou variáveis: verificar conflito.
- Siga as regras do `CLAUDE.md` (segredos, branch + PR sem merge, backups, avisar antes de reiniciar, honestidade no site).

## Regras desta tarefa

1. **Não iniciar** nenhum executável do servidor antigo (portas 6900/6121/5121 e o banco `ragnarok` são do RagnaVerse).
2. **Não importar** nenhum `.sql` antigo com dados. Só `CREATE TABLE` das tabelas que a BG usa, vazias.
3. Não copiar `conf\import`, senhas ou tokens do servidor antigo; mascarar se aparecerem na saída.
4. Tudo que for para o rAthena passa pelo repositório (`server/npc/` + `ragnarok-vps/*.ps1` com backup e `-Restaurar`).
   Nada de editar `C:\rathena` à mão sem script.
5. Mudança no **código-fonte do rAthena** (C++) só depois de o dono aprovar o plano da Etapa 1. Recompilar exige parar
   o servidor: avisar antes.

## Etapa 1: análise (só leitura) → entregar relatório ao dono

1. Rodar o inventário na pasta do servidor antigo:
   `.\ragnarok-vps\inventario-servidor-antigo.ps1 -Origem '<pasta>'` (saída em `C:\ragnaverse\inventario-antigo`).
2. Localizar **tudo** da BG antiga:
   - scripts de NPC (procure `bg_`, `waitingroom2bg`, `bat_`, `battleground`, `OnPCKillEvent`, nomes de modos como
     CTF/captura de bandeira, conquista, TDM, rush, eye of the storm, poring ball, etc.);
   - **comandos de script** que ela usa e que **não existem no rAthena atual**: comparar com
     `C:\rathena\doc\script_commands.txt` (ex.: `bg_*` customizados de pacotes como eAmod);
   - mudanças no **código-fonte** do emulador antigo ligadas à BG (`battleground.*`, `clif.*`, `script.*`, `pc.*`,
     `status.*`, `skill.*`): use `git diff` se houver `.git`; senão compare com o emulador original da mesma época;
   - **tabelas SQL** próprias (ranking, estatísticas, fila) e seus `CREATE TABLE`;
   - **mapas** próprios (`map_index`, `map_cache`, `mapflag`) e o que eles exigem no **cliente** (GRF, `.lub`, sprites,
     emblemas, `entryqueuelist.lub`, textos);
   - itens, monstros ou efeitos próprios usados pela BG (`db\import` do antigo);
   - configurações (`battle_conf`, `groups`) que a BG espera.
3. Entregar ao dono um relatório em português, curto, com:
   - lista dos **modos de BG** e o que cada um faz (regras, times, duração, prêmios, ranking);
   - para cada peça: **"funciona direto" / "precisa ajuste no script" / "precisa mudança no código C++" / "precisa
     arquivo no cliente"**, com estimativa de esforço;
   - conflitos com a BG nativa e com o cliente 2022;
   - recomendação: portar para o rAthena atual (esperado) ou não, e em que ordem implementar os modos.
   Gravar o relatório em `docs/bg-antiga-analise.md` (sem segredos) e **esperar o aval do dono**.

## Etapa 2: implementação (só depois do aval)

1. Branch nova a partir da `main` (`git checkout main; git pull; git checkout -b bg-antiga`).
2. Scripts da BG em `server/npc/bg/` (adaptados ao rAthena atual), registrados em `server/npc/ativos.txt` e aplicados com
   `ragnarok-vps/install-npcs.ps1` + `@reloadscript`. Textos do jogo **sem acentos** (o cliente mostra acento UTF-8 errado).
3. Tabelas SQL: arquivo `ragnarok-vps/bg-antiga.sql` só com `CREATE TABLE IF NOT EXISTS` e um `install-bg-antiga.ps1` que
   aplica (lendo a senha de `conf\import\inter_conf.txt`, sem imprimir), com `-Restaurar` que faz `DROP` só dessas tabelas.
4. Se a BG nativa conflitar: desligar no `npc\scripts_athena.conf` via script com backup (ou restaurar `install-bg.ps1`).
5. Mudanças em C++ (se aprovadas): commits pequenos, explicando cada uma; compilar como em `ragnarok-vps/windows-rathena.md`;
   avisar antes de parar os serviços.
6. Arquivos de cliente necessários: listar em `docs/bg-antiga-cliente.md` (não versionar GRF/binários grandes).
7. Testar em dupla (conta comum, não GM), anotar o resultado e só então: wiki/roadmap no site, novo backup zip em
   `C:\backups`, PR **sem merge** descrevendo o que foi testado e o que não foi.
