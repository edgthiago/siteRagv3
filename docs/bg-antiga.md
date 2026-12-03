# BG do servidor antigo (Extended Battleground) no RagnaVerse

Análise e decisões: `docs/bg-antiga-analise.md`. Cliente: `docs/bg-antiga-cliente.md`.

## Onde fica cada coisa (o pacote NÃO vai para o GitHub)

O repositório é público e o eBG é um pacote de terceiros (Easycore). Por isso:

| O quê | Onde | No Git? |
|---|---|---|
| Pacote como veio do servidor antigo | `C:\ragnaverse\ebg\pacote-original` | não |
| Arquivos adaptados ao RagnaVerse (conf, mensagens, scripts, SQL, emblemas) | `C:\ragnaverse\ebg\ragnaverse` | só git **local**, sem remoto |
| Código C++ do rAthena com o eBG | `C:\rathena-ebg`, branch local `ebg` (push bloqueado) | só git local |
| Trechos deixados para a fase 4 (skills de guilda) | `C:\ragnaverse\ebg\pendente-fase4` | não |
| `.exe` de antes do eBG | `C:\backups\rathena-exe-antes-ebg-20261203` e `C:\backups\bg-antiga-original\exe` | não |
| Instalador e documentação | `ragnarok-vps/install-bg-antiga.ps1`, `docs/bg-antiga*.md` | **sim** |

O instalador recusa rodar se a origem do eBG estiver dentro da pasta do repositório.

## Fases

| Fase | Conteúdo | Situação |
|---|---|---|
| 1 | Núcleo C++ (fila com rodízio, prêmios, estatísticas, anti-AFK, times como "guilda") + **Team DeathMatch** | em teste |
| 2 | Domination e Capture the Flag | depois |
| 3 | Conquest | depois |
| 4 | Skills de guilda dentro da BG (`skill.cpp`, reescrito à mão) | depois |
| 5 | Ranking de BG no site/FluxCP | depois |

## O que mudou no código (fase 1), além do pacote

O patch é de dez/2024 e o rAthena da VPS é de dez/2026. Portar exigiu:

- **Herança do `block_list`**: o rAthena novo usa `sd->x`, `sd->id` (antes `sd->bl.x`). ~170 trechos convertidos.
- **API de SQL nova** no char-server (`stmt.BindColumn(...)`, tipos `SQLDT_UINT16/32`).
- **Trechos encaixados em lugar errado** pelo `patch` (tolerância): 8 achados e recolocados (ex.: bloqueio de
  venda de consumível de BG tinha caído dentro de `clif_blown`; a fila pela janela do cliente ficaria sempre muda).
- **Defeitos do próprio eBG corrigidos**:
  - expulsão por AFK apagava o jogador da lista enquanto a percorria (podia derrubar o map-server);
  - `== (bg_id || woe_id)` em troca/venda comparava com 1 (o bloqueio de negociar itens de BG não funcionava);
  - dano em chefe contava dano em **qualquer** monstro (`>= 21406 || <= 21408`);
  - `if (!&g)` nunca detectava guilda nula nos pacotes de guilda (risco de travar o servidor);
  - IDs 794–796 das "skills" falsas colidiam com `NPC_SLOWSKILL` (795) do rAthena 2026: agora 990–992;
  - mapflags novos inseridos no meio da lista (renumeravam os oficiais): movidos para o fim;
  - no TDM, o time **vermelho** renascia na área do time azul.
- **Textos** em português, sem acento: mensagens 2000–2041, anúncios do núcleo e do TDM, nomes dos times
  ("Time Azul", "Time Vermelho").
- **Configuração**: sem bônus de VIP (`bg_reward_rates_vip: 0`), "ver equipamento estendido" desligado.
- **Happy Hour** mantido: 16h–18h e 20h–22h (relógio da VPS conferido: Brasília, sincronizado por NTP), +20% de prêmio.

## Instalar (VPS, PowerShell como Administrador)

```powershell
cd C:\Users\Administrator\siteRagv3
# 1) arquivos + tabelas no banco (NAO reinicia nada; seguro rodar com gente online)
.\ragnarok-vps\install-bg-antiga.ps1 -Modos TDM
# 2) trocar os .exe (PARA o char-server e o map-server: avise antes, derruba quem estiver online)
.\ragnarok-vps\install-bg-antiga.ps1 -Modos TDM -TrocarExecutaveis
```

Sem o passo 2 o servidor continua com os `.exe` antigos; os arquivos novos só valem depois da troca.

## Voltar atrás

```powershell
.\ragnarok-vps\install-bg-antiga.ps1 -Restaurar -TrocarExecutaveis   # arquivos e .exe de antes do eBG (derruba quem estiver online)
```

O `-Restaurar` volta ao backup feito **antes da primeira instalação** (`C:\backups\bg-antiga-original`), por mais
vezes que o instalador tenha rodado. As tabelas `char_bg`/`char_wstats` ficam no banco (não atrapalham).

## Testar a fase 1 em dupla (contas comuns, não GM)

1. Dois personagens **nível 80+** (o mínimo da fila). Para teste, um GM pode subir o nível de personagens de teste.
2. Cada um digita `@joinbg` (ou fala com o "Maroll Battle Recruiter" em Prontera 123,83 e outras cidades).
   O anúncio mostra quantos faltam; com 1 em cada time a partida começa.
3. Os dois vão para `bat_cc`. Conferir: nome do time sobre a cabeça, emblema, placar 50 × 50, renascer a cada 25 s
   no lado certo (azul em cima à esquerda, vermelho embaixo à direita).
4. Matar o outro algumas vezes; o placar desce. Para encerrar rápido, um GM usa `@bgstop`.
5. No fim, os dois voltam para a `bat_room` e recebem **War Badge** (20 vitória / 10 derrota). `@bgrank` mostra o ranking.
6. Ficar parado 30 s avisa AFK ao time; 60 s expulsa.

Se o cliente reclamar do mapa `bat_cc`: falta o redirecionamento do `docs/bg-antiga-cliente.md`.
Erros de script aparecem em `C:\rathena\logs` logo que o map-server liga.
