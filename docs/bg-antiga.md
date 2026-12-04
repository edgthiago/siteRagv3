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

## Fases e modos

Decisão do dono (03/12/2026): os **8 modos**, um por vez, cada um testado em dupla antes do próximo. Só entra no
rodízio o modo cujo mapa abre no cliente (`docs/bg-antiga-cliente.md`).

| Modo | Sigla no instalador | Mapa | Situação |
|---|---|---|---|
| Team DeathMatch | `TDM` | `bat_cc` | **testado em dupla: funcionou** |
| Domination | `DOM` | `bat_a04` | instalado (é jogado no Tierra Gorge, como no servidor antigo) |
| Capture the Flag | `CTF` | `bat_b02` | **testado em dupla: funcionou** |
| Conquest | `CQ` | `schg_cas06-08`, `arug_cas06-08` | instalado; renascer de 5 castelos corrigido depois do teste |
| Stone Control | `SC` | `bat_b04` | **testado em dupla: funcionou** |
| Bossnia | `BOSS` | `bat_cc2` | **testado em dupla: funcionou** (depois da correção do `strmobinfo`) |
| Rush | `RUSH` | `rush_cas01-04` | **testado em dupla: funcionou** |
| Double Inferno | `TI` | `region_8` | **testado em dupla: funcionou** |

Fases do código: 1) núcleo C++ (feito); 4) skills dentro da BG (feito, 03/12/2026); 5) ranking de BG no site (feito).

### Fase 4: skills dentro da BG (só o `map-server.exe` mudou)

O `skill.cpp` do rAthena 2026 foi refatorado (cada skill virou uma classe em `src/map/skills/`), então os trechos
do pacote foram reescritos à mão. Só o que existe na pré-renovação; skills de 3ª/4ª classe e Doram ficaram de fora.

- **Buffs de área para o time**: Magnificat, Glória, Adrenalina, Adrenalina Concentrada, Arma Perfeita e Força
  Violenta pegam no time inteiro em volta, **com ou sem grupo** (no eBG original só com grupo).
- **Skills de guilda do líder do time**: Ordem de Batalha, Regeneração, Restauração e Chamado Urgente, com o nível da
  "guilda" do time, recarga por time e aviso de quanto falta. Só o líder do time usa (`@leader` passa a liderança).
  O mapflag `noecall` (Domination e CTF) barra o Chamado Urgente — no original nunca era checado.
- **Estatísticas**: cura feita (no time e no time errado), skills de suporte, SP e zeny gastos em skills, gemas e
  Frasco de Veneno.
- **Consumíveis assinados** (Telma): fora do mapa deles, o servidor procura um item comum na mochila; no original a
  skill falhava mesmo com gemas normais.
- **Uivo/Piada Fria** não atingem quem está na área protegida de renascer.
- **Corrigido do original**: o Chamado Urgente de guilda comum (fora da BG) acessava ponteiro nulo e derrubaria o
  map-server.
- Funções novas em `src/map/ebg_skill.hpp` (fora do `battleground.hpp` para não recompilar o map-server inteiro).
- `.exe` de antes da fase 4: `C:\backups\bg-antiga-fase4-20261203-173145`.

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
  - Domination: o renascer do time vermelho acionava os warps de base do time azul; os contadores "Renasce em"
    apareciam sobre a terapeuta do outro time;
  - Capture the Flag (e Stone Control, copiado dele): quem entrava com a partida em andamento ia para uma célula
    **bloqueada** (dentro de parede). Uma checagem automática conferiu todos os destinos de warp dos 8 modos;
  - Capture the Flag: um `announce "bat_b0248",bc_all` de depuração mostrava esse texto ao servidor inteiro quando a partida acabava por tempo;
  - Stone Control: o fim da partida devolvia à `bat_room` quem estava no `bat_cc` (mapa do TDM), deixando todos presos no `bat_b04`;
  - Conquest e Rush: o rodízio de castelos chegava a um índice inexistente a cada 7 (Conquest) / 5 (Rush) partidas, e a partida começava sem paredes, pedras e Emperium;
  - Conquest: uma barricada do `schg_cas07` nascia num pilar (as 159 posições de monstros e cemitérios dos 6 castelos foram conferidas).
  - Bossnia: `strmobinfo` (obsoleto no rAthena 2026) dava erro de sintaxe e os guardiões nunca nasciam; trocado por `getmonsterinfo`. **Erros de script saem no `map-server.err.log`** (saída de erro), não no `.out.log`;
  - Rush e Conquest (5 dos 6 castelos): `$BG_Team1` (variável inexistente) no lugar de `$@BG_Team1` trocava o renascer quando o time azul defendia: atacantes renasciam dentro do castelo;
  - Conquest: anúncio de vitória com cor de variável nunca definida (texto preto);
  - Double Inferno: anúncio de vitória do time vermelho mostrava o nome do azul; empate dava 0 pontos (`$@tie_tie`); as caveiras ficavam no inventário depois da partida ou de abandonar.
- **Banco de monstros** do pacote no formato versão 3: atualizado para 5 (o leitor do rAthena 2026 não muda nada
  por versão; só tirava o aviso de "compatibilidade reduzida").
- **Textos** em português, sem acento: mensagens 2000–2041, anúncios do núcleo e dos modos, nomes dos times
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

## Acrescentar um modo

```powershell
.\ragnarok-vps\install-bg-antiga.ps1 -Modos TDM,DOM -TrocarExecutaveis   # lista COMPLETA dos modos que ficam ligados
```

Mapas novos exigem reiniciar o map-server (o `-TrocarExecutaveis` para e liga char e map; os .exe são os mesmos).
A ordem em `-Modos` é a ordem do rodízio. Com mais de um modo, a arena muda a cada 2 minutos sem partida; para
testar um modo específico, um GM usa `@rotate` até o anúncio mostrar a arena desejada e então os dois dão `@joinbg`.
Erros de script aparecem em `C:\rathena\logs` logo que o map-server liga.
