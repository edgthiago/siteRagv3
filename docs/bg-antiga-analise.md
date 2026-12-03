# BG do servidor antigo: análise (Etapa 1)

Data: 03/12/2026. Origem: `C:\Users\Administrator\Desktop\bg` (só leitura, nada foi executado, importado ou copiado
para o rAthena). Roteiro: `docs/tarefa-vps-bg-antiga.md`.

## Resumo em 5 linhas

1. A "BG antiga" é o pacote **Extended Battleground (eBG) v3**, de Easycore/~R, feito **para rAthena** (2023–2024).
   Não é outro emulador: **dá para portar para o nosso rAthena**, sem trocar de servidor.
2. Mas ele **não é só script**: tem um patch de **~4.000 linhas de C++** em 33 arquivos do código-fonte. Sem ele, nenhum
   modo funciona (os NPCs usam 25 comandos `bg_*` que só existem com o patch).
3. O patch foi feito para o rAthena de ~dez/2024. No nosso (01/12/2026), **133 de 180 trechos encaixam** e **47 conflitam**,
   quase todos porque o rAthena mudou muito em 2025–2026 (as habilidades saíram do `skill.cpp` e viraram arquivos
   separados em `src/map/skills/`). Esses 47 trechos têm que ser **reescritos à mão**.
4. O eBG **substitui** a BG nativa (Tierra/Flavius/KVM): as duas não rodam juntas.
5. O cliente vai precisar de **24 mapas novos** (a maioria são cópias com outro nome de mapas que já existem).

**Recomendação:** portar, sim, em fases. Estimativa total: **4 a 6 sessões de trabalho** (detalhe abaixo).

## O que tem na pasta

| Peça | Arquivos | O que é |
|---|---|---|
| Patch C++ | `extended_bg_v3.diff` (5.863 linhas) | Núcleo do sistema: fila com rodízio, prêmios, ranking, estatísticas, mapflags novos, habilidades de guilda na BG, comandos @ |
| Scripts | `Serverside\npc\custom\eBG\` (10 arquivos) | Núcleo (`bg_core`), sala/lojas (`bg_common`) e 8 modos |
| Banco do jogo | `Serverside\db\import\` | 9 monstros, 2 itens, 7 conquistas, 8 filas de BG, 24 mapas |
| SQL | `Serverside\sql\extended_bg.sql` | Tabelas `char_bg` (estatísticas de BG) e `char_wstats` (estatísticas de WoE) + 3 emblemas dos times |
| Site | `FluxCP\addon\bgstats\` | Páginas de ranking e estatísticas por modo + gerador de imagem do personagem (ROChargenPHP) |

Não há dados de jogador na pasta (contas, personagens etc.): bom, nada a filtrar.

## Os modos de BG

No servidor antigo, só **4 modos estavam ligados** no rodízio (`bg_core.txt`): **Conquest, Capture the Flag, Team
DeathMatch e Domination**. Os outros 4 estavam comentados.

| # | Modo | Mapa | Como funciona | Duração | Ligado no antigo? |
|---|---|---|---|---|---|
| 6 | **Conquest** | `schg_cas06-08`, `arug_cas06-08` (castelos) | Ataque × defesa de castelo: atacantes quebram barricadas e Guardian Stones até o Emperium | 6 min | Sim |
| 7 | **Capture the Flag** | `bat_b02` (Flavius) | Pegar a bandeira inimiga e levar até a sua base | 8 min | Sim |
| 9 | **Team DeathMatch** | `bat_cc` | Mata-mata por pontos | 15 min | Sim |
| 12 | **Domination** | `bat_a04` (Tierra) | Capturar e segurar bases; pontua quem controla mais | 15 min | Sim |
| 8 | Stone Control | `bat_b04` | Roubar pedras e levá-las às suas posições | 15 min | Não |
| 10 | Bossnia | `bat_cc2` | Matar o chefe (Baphomet/Lord of Death/Thanatos) do time inimigo | 15 min | Não |
| 11 | Rush | `rush_cas01-04` | Corrida para tomar o Emperium do castelo | 7 min | Não |
| 13 | Double Inferno | `region_8` | Matar e "sacrificar" caveiras (Blue/Red Skull) no altar | 15 min | Não |

Regras comuns (configuráveis):
- **Rodízio**: uma arena por vez; a cada 2 min sem partida passa para a próxima. Entrada por `@joinbg 0/1/2`
  (solo / grupo / guilda) ou pela janela de fila do cliente. Mínimo hoje: 1 por time, nível 80+ (bom para teste em dupla).
- **Times equilibrados**, aviso e expulsão de quem fica parado (AFK: aviso 30 s, expulsa 60 s), `@reportafk`,
  `@leader`, `@order`, habilidades de guilda (Emergency Call etc.) funcionando dentro da BG.
- **Prêmios**: War Badge (20 vitória / 10 derrota / 10 empate) + pontos de ranking ("fama") por ação.
  Na `bat_room` o NPC Erundek troca Bravery/Valor Badge por armas de BG e Telma vende consumíveis de BG.
  Todos os itens existem na pré-renovação.
- **Happy Hour**: +20% de prêmio das 16h às 18h e das 20h às 22h (anúncio automático).
- **Ranking e estatísticas** por personagem: vitórias, derrotas, abates, dano, cura, poções e gemas gastas etc.
  Também grava estatísticas de **WoE**. Comandos `@bgrank` e `@woerank`; páginas no FluxCP.

## Peça por peça

| Peça | Situação | Esforço |
|---|---|---|
| C++: `battleground.cpp/hpp`, `script.cpp`, `custom/script.inc` (comandos `bg_*`), `pc.cpp`, `char.cpp` (salvar estatísticas), `mmo.hpp` | **Precisa mudança no C++**; a maior parte encaixa, 5 trechos de `battleground.cpp` e 2 de `pc.cpp`/`chrif.cpp`/`char_mapif.cpp` conflitam | 1–2 sessões |
| C++: `clif.cpp` (pacotes: placar, emblema do time, revelar posição no mini-mapa) | **Precisa mudança no C++**; 9 trechos conflitam (o rAthena mudou a estrutura dos pacotes) | 1 sessão |
| C++: `skill.cpp` (cura/buff em área contando o time da BG, Emergency Call do time, cooldown de habilidade de guilda por time, estatísticas de cura) | **Precisa mudança no C++, reescrita**: 25 trechos conflitam porque as habilidades agora ficam em `src/map/skills/<classe>/*.cpp` | 1–2 sessões |
| `conf/battle/battleground.conf` (16 opções novas), `msg_conf` (mensagens 2000–2041; o nosso limite hoje é 1550, o patch aumenta) | Precisa ajuste (aplicar por script com backup) | pequeno |
| 8 filas (`battleground_db_ex.yml`), 9 monstros, 2 itens, 7 conquistas | **Funciona direto** (IDs livres no nosso banco; filas 6–13 não colidem com as nativas 1–5) | pequeno |
| Scripts dos 8 modos + núcleo + sala | **Funciona direto** depois do C++. Ajustes: textos em inglês (traduzir sem acento), mapflags `bg_consume`/`bg_topscore`/`bg_nomobmove` vêm do patch | 1 sessão (tradução + testes) |
| Tabelas `char_bg` e `char_wstats` | **Funciona direto** (criar vazias com `CREATE TABLE IF NOT EXISTS`; o SQL original usa `DROP TABLE`, que não vamos usar) | pequeno |
| 3 emblemas dos times (`INSERT INTO guild_emblems`) | É imagem do pacote, não dado de jogador. **Decisão do dono**: importar só esses 3 ou usar emblema padrão | pequeno |
| Addon FluxCP `bgstats` | **Precisa ajuste** (tema RagnaVerse, português). O ROChargenPHP precisa dos GRF do cliente; dá para deixar sem imagem no começo. Atenção: `ROChargenPHP\index.php` tem senha de banco do servidor antigo (não copiar) | 1 sessão |
| **Mapas no cliente** | **Precisa arquivo no cliente** (ver abaixo) | depende do cliente |

## Conflitos

- **BG nativa**: o eBG desliga Tierra/Flavius/KVM (`scripts_athena.conf`) e o recrutador nativo, e usa o mesmo mapa
  `bat_b02` e a mesma sala `bat_room`. O ajuste feito em `install-bg.ps1` (1 por time) deixa de valer. Se o eBG der
  problema, `-Restaurar` volta à nativa.
- **Cliente 2022 (PACKETVER 20220406)**:
  - 24 mapas novos no servidor. Os scripts usam 13: `bat_a04`, `bat_b04`, `bat_cc`, `bat_cc2`, `schg_cas06-08`,
    `arug_cas06-08`, `rush_cas01-04`, `region_8`. Os `bat_a0x`, `schg_cas0x`, `arug_cas0x` são cópias de mapas
    oficiais: normalmente basta o `resnametable.txt` do cliente apontar o nome novo para o mapa original
    (ex.: `bat_a04.gat#bat_a01.gat#`). `bat_cc`, `bat_cc2`, `rush_cas0x` e `region_8` precisam ser **conferidos no
    GRF** do cliente (podem não existir). Os outros 11 mapas não são usados por nenhum script: dá para não carregar.
  - Janela de fila do cliente: o `entryqueuelist.lub` precisa listar os nomes das filas novas (o eBG vem com
    `bg_queue_interface: no`, então dá para usar só `@joinbg` e o NPC).
  - Monstros novos usam sprites que o cliente já tem (`mob_avail`). Itens 8965/8966 (Blue/Red Skull, só no modo
    Double Inferno) podem aparecer como "item desconhecido" se o cliente não tiver.
- **Nosso rAthena já tem mudanças locais** (`defines_pre.hpp` do PACKETVER e outras): o patch tem que ser aplicado por
  cima delas, com backup.
- O pacote é para **renovação** em alguns pontos (efeitos de habilidades de 3ª classe no `skill.cpp`, `SC_CAMOUFLAGE`
  etc.). Em pré-renovação essas partes simplesmente não são usadas; não atrapalha.

## Recomendação

**Portar para o rAthena atual** (não trocar de emulador). Ordem sugerida:

1. **C++ do núcleo** (fila, rodízio, prêmios, comandos `bg_*`, estatísticas) + `battleground.conf` + tabelas vazias.
   Compilar e testar com **Team DeathMatch** (o modo mais simples). Exige parar o servidor para recompilar: aviso antes.
2. **Domination** e **Capture the Flag** (usam mapas Tierra/Flavius que o cliente já tem ou quase).
3. **Conquest** (castelos; depende do `resnametable` do cliente).
4. **Habilidades de guilda e cura em área por time** (parte reescrita do `skill.cpp`).
5. Ranking no FluxCP/site.
6. Os 4 modos que estavam desligados no antigo (Stone Control, Bossnia, Rush, Double Inferno), só se o dono quiser.

Pré-requisito prático: **o cliente precisa estar entrando no jogo** (pendência nº 1 do `CLAUDE.md`) para testar
qualquer modo. Dá para adiantar o C++ e compilar antes disso.

## Perguntas para o dono (para liberar a Etapa 2)

1. Pode seguir com o porte (mudança no código C++ do rAthena, com recompilação e parada do servidor quando avisado)?
2. Quais modos quer: só os 4 que estavam ligados no antigo, ou os 8?
3. Os 3 emblemas dos times: importar do pacote (são imagens, não dado de jogador) ou usar emblema padrão?
4. Manter Happy Hour (16–18h e 20–22h) e "VIP ganha +50%"? Hoje não temos VIP, então essa opção ficaria sem efeito.
