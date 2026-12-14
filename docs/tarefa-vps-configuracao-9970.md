# Tarefa para o Claude da VPS: revisar e fechar a configuração 99/70 (dez/2026)

> **Como usar:** na VPS, abra o Claude Code na pasta do repo e diga:
> `leia o arquivo docs\tarefa-vps-configuracao-9970.md e execute a Fase A`.
> Depois que o dono responder as decisões da Fase B, peça: `execute a Fase C`.

Servidor: rAthena **pré-renovação**, teto **99/70** (classes transcendentais), cliente `PACKETVER 20220406`.
Rates atuais (CLAUDE.md, 03/12/2026): EXP base/classe **1000x** (vários níveis por monstro), drop normal **10000x**,
drop de MVP **1000x**. Ou seja: hoje o RagnaVerse é um servidor **super rate**. Tudo abaixo parte disso.

---

## Regras para você (Claude da VPS)

1. **Fase A é só leitura.** Não altere nada antes do dono aprovar a lista da Fase B.
2. **Nunca edite os arquivos originais** de `C:\rathena\conf\battle\*.conf` nem `C:\rathena\db\pre-re\*`.
   Toda mudança vai nos arquivos de *import*: `conf\import\battle_conf.txt`, `conf\import\char_conf.txt`,
   `conf\import\login_conf.txt`, `conf\import\map_conf.txt`, `db\import\*.yml`. Assim um update do rAthena não apaga nada.
3. **Backup antes de cada arquivo** (`<arquivo>.bak-config9970-AAAAMMDD-HHMM`) e zip em `C:\backups` ao final.
4. `conf\import` e `db\import` **nunca vão para o Git** (regra 1 do CLAUDE.md). Mascare senhas na saída.
5. **Rates, regras e preços são decisão do dono.** Os valores "propostos" abaixo são sugestões com base nos concorrentes.
6. **Avise antes de reiniciar** o map/char/login (derruba quem está jogando). Junte tudo e reinicie **uma vez só**.
7. Depois de aplicar, **não edite o site na VPS**. Se algum texto do site/wiki precisar mudar, escreva a lista em
   `C:\ragnaverse\site-precisa-mudar.txt` para o dono pedir ao Claude do GitHub.

---

## Fase A: auditoria (só leitura)

Gere `C:\ragnaverse\auditoria-config-9970.txt` com uma tabela **chave | arquivo | valor efetivo hoje | proposto | ok?**
para **todas** as chaves das seções 1 a 12 abaixo. "Valor efetivo" = o do `conf\import` se existir, senão o do arquivo
original. Confira também, e anote no topo do relatório:

- versão/commit do rAthena (`git -C C:\rathena log -1 --oneline` ou o `C:\rathena-ebg`, de onde vêm os `.exe`);
- se `src\config\core.hpp` tem `ADJUST_SKILL_DAMAGE` ligado (necessário para `skill_damage_db`);
- se `PACKET_OBFUSCATION` está ligado (`src\config\packets.hpp`) — só anotar, é decisão junto com o cliente;
- erros/avisos atuais em `map-server.err.log` (últimas 50 linhas, resumidas);
- lista dos comandos do grupo 0 (jogador) e do grupo VIP em `conf\groups.yml`;
- NPCs utilitários carregados (Warper, Healer, Buffer, Reset, Estilista, Armazém, Refinador, Kit inicial): quais existem.

Termine mostrando ao dono **só as linhas em que o atual difere do proposto**, agrupadas pelas perguntas da Fase B.

---

## 1. Rates e progressão (`conf\battle\exp.conf`)

| Chave | Proposto | Por quê |
|---|---|---|
| `base_exp_rate` / `job_exp_rate` | **manter 100000 (1000x)** ou decisão do dono | Concorrentes super rate 99/70: Infinity Ro 1000x/1000x/200x; os 255/120 vão de 3000x a 10000x |
| `multi_level_up` | `yes` (já é o comportamento atual) | Com 1000x, sem isso o jogador sobe 1 nível por monstro |
| `multi_level_up_base` / `_job` | `0` (sem limite) | idem |
| `max_exp_gain_rate` | `0` | evita corte de EXP em monstros fortes |
| `quest_exp_rate` | igual ao base | quests de classe não ficam inúteis |
| `mvp_exp_rate` | igual ao base | |
| `death_penalty_type` / `death_penalty_base` / `death_penalty_job` | `1` / `100` / `100` (1%) | padrão oficial; em 1000x quase não pesa, mas mantém risco |
| `pvp_exp` | `no` | ninguém perde EXP morrendo em PvP (padrão dos concorrentes) |
| `exp_calc_type` | `0` | |

Conferir também `db\pre-re\job_exp.yml` e `job_stats.yml`: teto 99 base / 50 classe 1 / 70 classe 2-trans.
Homúnculo (`conf\battle\homunc.conf`, `homunculus_exp_gain`?) e pet (`pet.conf`: `pet_catch_rate`, `pet_exp_rate`,
`pet_hungry_delay_rate`) acompanhando a rate: **anotar valores**, propor `pet_catch_rate: 300`.

## 2. Drops (`conf\battle\drops.conf`) — **o ponto mais urgente**

Com drop 10000x, **todo item comum e toda carta caem em 100%**: a economia, o Mercado do site e os "Drops raros"
perdem sentido. Nenhum concorrente super rate faz isso com **cartas**; todos limitam a chance de carta à parte:

| Concorrente | Drop | Carta normal | Carta MVP |
|---|---|---|---|
| Infinity Ro (99/70, 1000x) | 200x | 2% | 0,01% |
| RagnaCore (5000x) | 1000x | 3% | 1,5% (raras 0,1–0,5%) |
| SevenRO (7000x) | 1000x | 10% | 3% (especial 1%) |
| Grimverse (4000x) | — | 10% | 2,5% (rara 0,25%) |
| PlayKomorebi (250x) | 100x | 1% | 0,01% |
| MyRO (3x, clássico) | 10x | 15x | 15x |

Chaves (100 = 1x; carta oficial tem 0,01%, então `item_rate_card: 300` ≈ 3%):

| Chave | Proposto (opção "Super rate equilibrado") |
|---|---|
| `item_rate_common` / `_heal` / `_use` / `_equip` (e `_boss`) | `20000`–`100000` (200x–1000x) — decisão do dono |
| `item_rate_card` | `300` (≈3%) |
| `item_rate_card_boss` (mini-chefes) | `200` |
| `item_rate_mvp` (prêmio direto do MVP) | `100000` (1000x, como hoje) |
| `item_rate_treasure` | `100000` |
| `item_drop_card_min` / `_max` | `1` / `500` (teto 5%) |
| `item_drop_mvp_max` | `10000` |
| `item_logarithmic_drops` | `no` |
| `rare_drop_announce` | `1` (anuncia drops ≤0,01% — combina com a página "Drops raros") |
| `drop_rate0item` | `no` |

Cartas de MVP ficam no drop normal do MVP: limitar com `item_drop_card_max` vale para elas também; se o dono quiser
MVP card bem raro (0,01%–1%), usar `item_rate_card_boss` + item a item em `db\import\mob_db.yml` (só se pedido).

## 3. Atributos, ASPD e movimento (`conf\battle\player.conf`)

| Chave | Proposto | Base |
|---|---|---|
| `max_aspd` | **190** | Padrão 99/70: MyRO 190, Infinity Ro 190 (BR costuma anunciar 195; 196/197 é coisa de 255/120) |
| `max_third_aspd` / `max_extended_aspd` | 190 / 190 | sem 3ª classe; Ninja/GS/TK iguais |
| `max_parameter` | 99 | 99/70 clássico |
| `max_trans_parameter` | 99 | |
| `max_baby_parameter` | 80 | oficial |
| `max_extended_parameter` | 99 | |
| `transcendent_status_points` | 52 | oficial |
| `max_walk_speed` | 300 | |
| `max_hp` / `max_sp` (se existir na versão) | padrão | |
| `max_cart_weight` | 8000 | |
| `natural_healhp_interval` / `natural_healsp_interval` | padrão (6000/8000) | |
| `idletime_option` | padrão | |

## 4. Conjuração e "delay" (`conf\battle\skill.conf`)

| Chave | Proposto | Observação |
|---|---|---|
| `casting_rate` | 100 | |
| `delay_rate` | 100 | |
| `castrate_dex_scale` | **150** (conjuração instantânea com 150 DEX, oficial pré-renovação) | super rates 255 usam 150 também; não baixar sem motivo |
| `delay_dependon_dex` / `delay_dependon_agi` | `no` / `no` | oficial: DEX/AGI não reduzem pós-conjuração. Ligar quebra o PvP (mago sem delay) |
| `min_skill_delay_limit` | 100 | |
| `default_walk_delay` | 300 | |
| `no_skill_delay` | 2 (só monstros sem delay) | |
| `skill_amotion_leniency` | 90 | |
| `skill_delay_attack_enable` | yes | |
| `skill_add_range` | 0 | |
| `skill_out_range_consume` | no | |
| `skillrange_from_weapon` | 0 | |
| `gvg_traps_target_all` | yes | |
| `firewall_hits_on_undead` | 1 | |
| `display_status_timers` | yes | |
| `skill_wall_check` | yes | |

Ajustes **pontuais** de conjuração/delay (como os do MyRO) vão em `db\import\skill_db.yml`, skill a skill — ver seção 7.

## 5. Grupo e guilda (`conf\battle\party.conf`, `guild.conf`)

| Chave | Proposto |
|---|---|
| `party_share_level` | 15 (oficial; super rate costuma usar 15–30 — decisão do dono) |
| `party_even_share_bonus` | 10 (+10% por membro, dupla ajuda) |
| `show_party_share_picker` | yes |
| `party_hp_mode` | 0 |
| `guild_exp_limit` | 50 |
| `max_guild_alliance` | 3 |
| `guild_max_castles` | 0 (sem limite) — rever quando houver público |
| `guild_skill_relog_delay` | 300000 (padrão; evita relogar para resetar skills de guilda) |

## 6. Monstros e MVP (`conf\battle\monster.conf`)

| Chave | Proposto | Por quê |
|---|---|---|
| `mob_spawn_delay` | 100 | |
| `boss_spawn_delay` | 100 (ou 50 = MVP volta na metade do tempo, decisão) | super rates costumam acelerar MVP |
| `mob_count_rate` | 100 (ou 150 nos mapas de upar) | |
| `mvp_tomb_enabled` | yes | combina com o Cronômetro de MVP |
| `monster_hp_rate` / `mvp_hp_rate` | 100 | |
| `monster_loot_type` | 0 | |
| `monster_active_enable` | yes | |
| `ks_type` / `@noks` | anotar | |
| `mob_slaves_inherit_speed` | padrão | |

## 7. Balanceamento de classes (pré-renovação 99/70)

**Regra de ouro:** não mexer em nada sem o dono escolher item a item. Nada disso existe ainda; é proposta.
Ferramentas, por ordem de preferência:
1. `db\import\skill_damage_db.txt` — muda dano de uma skill por % e por tipo de mapa (PvE/PvP/GvG/BG) sem recompilar
   (requer `ADJUST_SKILL_DAMAGE`, conferir na Fase A).
2. `db\import\skill_db.yml` — muda conjuração, pós-conjuração, cooldown, custo, alcance.
3. Mudança de fórmula = C++ (recompilar no `C:\rathena-ebg`): **só com pedido explícito**.

Problemas conhecidos da pré-renovação em servidor alto (o que os concorrentes costumam ajustar):

| Classe/skill | Problema típico | Ajuste que concorrentes usam (exemplo: MyRO) | Proposta para o RagnaVerse |
|---|---|---|---|
| Monge/Mestre — Asura Strike | mata qualquer um com 1 golpe em PvP/WoE | redução só em PvP/GvG | `skill_damage_db`: −30% em PvP/GvG, 100% em PvE |
| Bruxo — Meteor Storm / Lord of Vermilion | domina a WoE | MyRO: Meteor com menos pós-conjuração e intervalo | manter oficial; rever após teste de WoE |
| Sacerdote — Magnus Exorcismus | pós-conjuração 4 s | MyRO: 4 s → 3 s | opcional |
| Ninja | fraco fora de Final Strike | MyRO: Haze Slash 1 s → 0,5 s, Shuriken sem divisão de dano, Flaming Petals/Freezing Spear/Wind Blade 10 acertos | opcional, testar |
| Justiceiro (Gunslinger) | fraco | MyRO: Gatling Fever ASPD dobrado, Desperado/Tracking mais rápidos, Madness Canceller 2 esferas | opcional |
| Taekwon/Mestre TK/Espiritualista | frágeis | MyRO: +15% HP base, Espírito do Mestre TK etc.; Espiritualistas em PvP com dano mínimo | opcional |
| Super Aprendiz | fraco no fim | MyRO: Olho Mágico (Third Eye) | opcional |
| Mercador — Desconto/Superfaturar/Identificar | inúteis com 1000x | MyRO removeu; todos os itens caem identificados | `drops.conf`/`item_db`: itens caem identificados |
| Cavaleiro/Templário — mastery de espada/lança | sem ASPD | MyRO: +1% ASPD por nível | opcional |
| Mercenário/Arruaceiro — Sonic Blow | fórmula | MyRO: 200+80×nível | não mexer |
| Bardo/Odalisca | dependem de grupo | MyRO: Lição de Música/Dança dão ASPD | opcional |

Na Fase A: liste quais desses o rAthena já trata de forma oficial e mostre ao dono os **3 a 5 ajustes mais pedidos**.
Na Fase C, só aplique os aprovados, um por um, e registre em `C:\ragnaverse\MUDANCAS.txt`.

## 8. PvP, WoE e BG (`conf\battle\battle.conf`, agenda, mapflags)

**Dano em PvP/WoE** (chaves `gvg_*` e `pvp_*` do `battle.conf`):

| Chave | Proposto (WoE) | Concorrente |
|---|---|---|
| `gvg_short_attack_damage_rate` / `gvg_long_attack_damage_rate` / `gvg_weapon_attack_damage_rate` | 80 | MyRO: ataque normal 80% |
| `gvg_magic_attack_damage_rate` / `gvg_misc_attack_damage_rate` | 60 | MyRO: skills 60% (oficial também é 60) |
| `gvg_flee_penalty` | 20 | MyRO: −20% Esquiva |
| `pvp_*` | 100 (padrão), anotar | |

**Agenda** (`npc\guild\agit_controller.txt` ou o script de agenda em uso): **não ligar WoE automática com 2 jogadores.**
Deixar pronta e desligada. Concorrentes: MyRO 2 sessões no sábado; RevivalRO 10 por semana. Proposta para o lançamento:
**sábado 21:00–22:00**, 2 castelos, e **conferir que não bate com a agenda de eventos** (`eventos_agenda.txt` não tem evento
às 21:00 de sábado; manter assim).

**Restrições em castelo** (padrão do mercado, ver MyRO): proibir Teleporte, Portal, Parede de Gelo, Recuar, Assumptio
(e removê-lo ao entrar), Pacto Matrimonial ("Saudades de você"), Chamar Pais/Bebê, Porta Dimensional;
cartas de MVP sem efeito na WoE **(opcional, decisão)**; sem alianças **(opcional)**. Implementar com `NoCast`/`Restrictions`
do `db\import\skill_db.yml` e restrições de item da versão instalada (conferir como esta versão do rAthena faz).

**BG:** já instalada (Extended Battleground). Só lembrar a pendência `MinPlayers: 1` por time.

**PvP:** `misc.conf` → `pk_mode: 0`; salas de PvP com mapflag `nightmaredrop` desligado; `duel_*` padrão.

## 9. Conta, personagem e início (`conf\import\char_conf.txt`, `login_conf.txt`)

| Chave | Proposto |
|---|---|
| `start_point` | Prontera (ou mapa de novato, decisão) |
| `start_zeny` | 0 (o Kit Inicial entrega o resto) |
| `start_items` | padrão (Faca/Camisa) + kit pelo NPC |
| `chars_per_account` / `max_chars` | 9 / 9 |
| `char_del_delay` | 86400 (24 h) — evita apagar no impulso |
| `char_del_level` | 0 |
| `allowed_regs` / `time_allowed` | 1 / 10 (limita criação em massa) |
| `dynamic_pass_failure_ban` | yes (5 erros em 5 min) |
| `ipban_enable` | yes |
| `group_id_to_connect` | -1 |
| `client_hash_check` | off (até o cliente definitivo existir) |
| `use_MD5_passwords` | anotar; **não trocar** sem plano (FluxCP precisa casar) |
| `max_connect_user` / limite por IP | anotar; regra de **2 clientes por pessoa** fica no rascunho de regras |

## 10. Itens, comércio e economia (`conf\battle\items.conf`, `feature.conf`)

| Chave | Proposto |
|---|---|
| `vending_max_value` | 1000000000 |
| `vending_over_max` | yes |
| `vending_tax` | 0 (ou 100 = 1% acima de 10 M, como oficial; decisão) |
| `item_check` | no |
| `item_use_interval` | 100 |
| `cashshop_show_points` | yes |
| `allow_consume_restricted_item` | no |
| `feature.autotrade` / `autotrade_monsters_ignore` | yes |
| `feature.buying_store` / `search_stores` | yes / yes |
| `feature.barter` | yes (Loja de Eventos usa) |
| `feature.achievement` / `attendance` / `roulette` / `rodex` | anotar; manter ligados |
| Itens dropados já identificados | sim (padrão dos concorrentes; `drops.conf`/`item_db`) |
| Refino | **oficial** (sem refino seguro além do Hollgrehenn); decisão se quiser `+7` seguro como alguns BR |

## 11. Comandos para todos os jogadores (`conf\groups.yml`, grupo `Id: 0`)

Padrão do mercado (MyRO, RevivalRO e BR): `@autoloot`, `@alootid`, `@autoloottype`, `@noks`, `@showexp`, `@showdelay`,
`@whodrops`, `@mobinfo`/`@mi`, `@iteminfo`/`@ii`, `@whereis`, `@time`, `@autotrade`/`@at`, `@go` *(decisão: o MyRO não tem,
o RevivalRO tem)*, `@commands`, `@rates`, `@duel`/`@accept`/`@reject`/`@leave`, `@hidepet`? (se a versão tiver), `@storage` *(decisão)*.
Grupo VIP: manter o que já foi instalado. **Depois:** listar para o dono o que mudou, porque a `wiki-comandos.html` do site
precisa bater (vai para `site-precisa-mudar.txt`).

## 12. Logs, segurança e manutenção (`conf\log_athena.conf`, `map_athena.conf`, `inter_athena.conf`)

| Chave | Proposto |
|---|---|
| `log_commands` | 1 (todo comando de GM fica registrado — transparência) |
| `log_chat` | GM e global só se o dono quiser (privacidade) |
| `log_filter` / `enable_logs` | trocas, vendas, MVP, cartas, zeny (já parcialmente ligado) |
| `autosave_time` | 300 |
| `minsave_time` | 100 |
| `save_settings` | padrão |
| Canais (`conf\channels.conf`) | `#main` (global) e `#trade` ligados, textos em PT |

---

## Fase B: perguntas para o dono (copie estas e espere a resposta)

1. **Rates:** manter EXP 1000x? **Drop:** manter 10000x ou baixar para 200x–1000x? **Cartas:** limitar a ~3% (comum) e
   quanto para MVP (0,01%? 1%? 1,5%)?
2. **ASPD máximo 190** e atributos 99 (padrão 99/70)? Ou 195 como vários BR?
3. **Conjuração instantânea com 150 DEX** (oficial) — manter?
4. Quais ajustes de classe da seção 7 aplicar (escolher por número/linha)?
5. **WoE:** dia/hora, quantos castelos, cartas de MVP valem na WoE?, alianças?, redução de dano 80/60?
6. **Party:** diferença de nível 15 ou maior? Bônus de +10% por membro?
7. **MVP:** voltam no tempo normal ou na metade?
8. Comandos extras para jogadores: `@go`? `@storage`? 
9. Refino oficial ou seguro até +7?
10. Taxa na venda (`vending_tax`)?

## Fase C: aplicar (só o aprovado)

1. Backup de cada arquivo tocado + zip `C:\backups\config9970-AAAAMMDD.zip`.
2. Escrever as chaves aprovadas nos arquivos de `import` (comentário `// RagnaVerse AAAA-MM-DD: motivo`).
3. Rodar a checagem de sintaxe: subir o map-server de teste ou olhar o `map-server.err.log` logo após o restart.
4. **Avisar o dono**, reiniciar login/char/map **uma vez** (NSSM: `RagnaVerse-RA-*`), conferir que os 3 serviços subiram.
5. Testar no jogo com conta comum: `@rates`, ASPD de um personagem com AGI alta, conjuração de um mago com 150 DEX,
   drop de carta (matar 100 Porings e contar), comando `@autoloot`, mapa de WoE com `@agitstart` (GM) e skill proibida.
6. Confirmar que o site mostra as rates novas (a API lê de `conf\import\battle_conf.txt`).
7. Registrar em `C:\ragnaverse\MUDANCAS.txt` e escrever `C:\ragnaverse\site-precisa-mudar.txt` (wiki, servidor.html,
   wiki-comandos.html, wiki-upar.html) para o dono levar ao Claude do GitHub.
8. Relatório final ao dono: o que mudou, o que foi testado e passou, o que ficou pendente.

---

## Fontes (pesquisa de 14/12/2026)

Anúncios dos próprios servidores (não testados jogando; números divergem entre fontes, conferir antes de copiar):
[MyRO — informações, mudanças e WoE](https://my-ro.com/cp/) ·
[RevivalRO Loki](https://loki.ragnarevival.com/) ·
[RagnaCore (MU Top 100)](https://www.mutop100.com/ragnarok-online/ragnacore-282) ·
[RagnaTOP High Rates](https://ragnatop.org/category/High-Rates/) (Infinity Ro, SevenRO, Grimverse, PlayKomorebi, Cristaly) ·
[TopRagnarok BR — Rate Alto](https://www.topragnarok.com.br/index.php?cat=Rate+Alto) ·
[TopRagnarok BR](https://www.topragnarok.com.br/) ·
[rAthena — delays na pré-renovação](https://rathena.org/board/topic/106569-pre-renewal-skill-delays/).
Pesquisa anterior de mercado (feita quando as rates eram 1x): `docs/pesquisa-concorrentes-2026-12.md`.
