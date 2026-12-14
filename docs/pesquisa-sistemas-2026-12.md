# Pesquisa: sistemas de outros servidores que podem entrar no RagnaVerse (14/12/2026)

Continuação de `docs/pesquisa-concorrentes-2026-12.md` (03/12) e `docs/plano-ideias-emperiumbr.md` (13/12).
Aqui entra **só o que ainda não foi levantado nem feito**. Já existem ou já estão planejados e por isso
ficam de fora: VIP, 10 eventos automáticos, ROTD, MVP vs MVP, Guerra/Invasão de MVP, Tesouro Perdido,
Ponto Quente, Desafio Real, rankings (MVP, PvP, BG, Corrida 99), casas, Point Guild, Pontos Online,
check-in, Missões de Caça, Busca de Grupos, Transparência de Cartas MVP, Healer, Battleground.

**Como ler:** os dados vêm das páginas dos próprios servidores (wikis em GitBook/GitHub Pages e sites de
ranking). Nada foi testado jogando. Os sistemas mais bem documentados são os do **Ragnalothus**
(pré-renovação 99/70, brasileiro), por isso aparecem mais. Não foi possível ler iRis e HoneyRO (domínios fora
do ar ou bloqueados nesta sessão).

Legenda: **P** pequeno (horas) · **M** médio (1-2 dias) · **G** grande · **N** já vem no rAthena (só ligar/testar) ·
**R** pede reiniciar o map-server · **@r** basta `@reloadscript`.

---

## 1. Resumo

1. **O que mais aparece nos concorrentes e o RagnaVerse ainda não tem:** NPCs de serviço clássicos (teleporte,
   reset, removedor de cartas), instâncias, mapas com bônus de EXP sorteados, visual de chapéu (costume),
   reciclador de cartas, monstros campeões, bônus de conta ("legado"), facções e votação.
2. **Várias coisas já vêm no rAthena** e só precisam ser conferidas: instâncias da pré-renovação, NPCs de
   teleporte/reset/removedor de cartas em `npc/custom/`, `@duel`.
3. **Falta um destino para os Pontos Online.** Eles já são contados, mas "ainda não há loja". É o item de maior
   retorno e menor esforço desta lista.
4. **O que evitar continua igual** (seção 5): auto-ataque, cassino/aposta, comprar atributos, passe de batalha pago.

---

## 2. Rápidos (P), quase todos nativos

| # | Sistema | Quem tem | Como entraria no RagnaVerse | Onde |
|---|---|---|---|---|
| 1 | **Loja dos Pontos Online** | NeonRO ("recompensa por tempo online"), Ragnalothus (moedas trocáveis) | NPC de troca (barter, igual à `Shop_Eventos`) com consumíveis e visuais. Sem itens de poder. Fecha uma ponta solta do roadmap ("ainda não há loja") | `server/npc/pontos_online.txt` @r |
| 2 | **Teleportadora** com mapas de upar e de MVP | Cozy, Siege of Midgard, Ragnalothus | Conferir se `npc/custom/warper.txt` do rAthena está ligado. Se não, ligar e traduzir. Decidir: grátis ou com custo em zeny | N @r |
| 3 | **Resetadora** de status/skills | Cozy, Ragnalothus, Midgard Tales | `npc/custom/resetnpc.txt` (nativo). Em rate baixa, cobrar zeny ou limitar (ex.: 1 grátis por personagem) | N @r |
| 4 | **Removedor de cartas** | Cozy, Ragnalothus | `npc/custom/card_remover.txt` (nativo; tem chance de falha configurável) | N @r |
| 5 | **@duel** (duelo 1x1 fora da arena) | Cozy | Comando nativo; liberar no grupo 0 em `groups.yml`. Pedir junto com os outros comandos do P1.1 da pesquisa anterior (um restart só) | N **R** |
| 6 | **Limite de 2 clientes por pessoa** | ZoeRO, Siege of Midgard, Ragnalothus | Regra (`docs/regras-rascunho.md`, item multi-conta) + checagem por IP/MAC num script de login. Decidir junto com as regras | @r |
| 7 | **Bônus de party de 10% por membro** | ZoeRO, RetRO | Já estava no P1.3 da pesquisa anterior; reforçado: os dois servidores clássicos lidos usam 10% | N **R** |

## 3. Médios (M), scripts próprios

| # | Sistema | Quem tem / como funciona lá | Versão RagnaVerse |
|---|---|---|---|
| 8 | **Mapas de EXP e Masmorra do Dia** | Ragnalothus: a cada 2 dias sorteia 3 mapas (até 45, 45-75, 75-99) com +25% de EXP; todo dia uma masmorra com +30%. Comando `@mapexp`. Soma com o Dia das Raças | Mesmo esqueleto do `rotd.txt` (sorteio à meia-noite + `OnNPCKillEvent` dando EXP extra). Site: bloco "Hoje" na home lendo uma tabela, igual ao ROTD. Combina com o "Onde upar" do painel |
| 9 | **Legado da conta** | Ragnalothus: cada classe que chega ao 99 na conta dá um bônus pequeno a todos os personagens da conta (ex.: Cavaleiro 99 = +5% HP; Super Aprendiz = +2 em todos os atributos). `@legado` mostra | Script de login (`OnPCLoginEvent` + `bonus_script`) lendo a tabela da Corrida 99 que **já existe** (`ragnaverse_corrida99`). Bônus pequenos (1-3%) para não pesar no PvP/WoE. Página no site: "Seu legado" no painel |
| 10 | **Chapeleira (chapéu vira visual)** | Ragnalothus: chapéu sem refino/carta vira costume, custa 1 Agulha e Linha (cash ou zeny); 330 chapéus aceitos | Script com `costume`/`setequipoption` (há função pública de 2026 compatível com rAthena, de Racaae no fórum). Encaixa na Loja de Cash sem ser P2W (só visual) |
| 11 | **Reciclador de cartas** | Ragnalothus: 5 cartas comuns + 1.000.000z = 1 carta sorteada (95% comum, 4% chefe, 1% MVP). HoneyRO também tem | Dá uso às cartas inúteis. Na versão RagnaVerse, **sem carta de MVP** no sorteio (protege a economia) e taxa em zeny (tira zeny de circulação) |
| 12 | **Monstros campeões** | HoneyRO, AureumRO | Monstro comum que nasce raramente com aura, mais HP e drop extra (`setunitdata` + `OnNPCKillEvent`). Anúncio no mapa. Precisa calibrar com as rates definitivas |
| 13 | **Instâncias da pré-renovação** | Quase todos os 99/70 anunciam instâncias | O rAthena já traz Endless Tower, Orc's Memory, Sealed Shrine e Nidhogg's Nest. Testar se estão carregadas e se o cliente 2022 abre a janela de instância. Depois: página na wiki com nível, cooldown e prêmio | 
| 14 | **Votar e ganhar** | Sakura-RO ("Vote For Point"), pesquisa anterior P3.11 | Página `/votar` no painel + NPC. Só quando o servidor for divulgado |
| 15 | **Indicação de amigos** | iRis (não confirmado) | Código de indicação no cadastro do FluxCP; quem indicou ganha prêmio quando o indicado chega ao nível X (evita conta fantasma). Só com público |

## 4. Grandes (G), para quando houver jogadores

| # | Sistema | Como funciona lá | Observação |
|---|---|---|---|
| 16 | **Facções** | Ragnalothus: Vermelha × Azul, placar semanal em 7 categorias (MVP, PvP, cartas...); a vencedora ganha +10% EXP/drop até domingo; troca de lado só do dia 1 ao 3; guerra mensal | Precisa de muita gente. O placar pode reaproveitar os rankings que já existem |
| 17 | **Mergulho no Abismo** (instância em ondas) | Ragnalothus: nível 60+, 2 vezes por dia, profundidade sobe a cada minuto (até 30), fragmentos por abate, morrer perde tudo, prêmios por faixa | Bom conteúdo de grupo; dá para começar com 10 ondas na arena de eventos (`sec_in02`) antes de virar instância |
| 18 | **Coleção de cartas / bestiário** | AureumRO, Tales of NewBRO, HoneyRO ("Monster Hunter") | "Registrar" a carta (ela some) para ganhar bônus pequeno permanente da coleção. Site: álbum por conta no painel. Cuidado: tira cartas do mercado |
| 19 | **Duelo de Cartas** (minijogo) | Ragnalothus: baralho de 12 cartas, 3 locais, 6 turnos, torneio semanal | Muito trabalho; diversão boa mas fora do núcleo do jogo |
| 20 | **Chat com tradução** (`@translate`) | iRis | Só se vier público estrangeiro |

## 5. Encontrado, mas não recomendado

- **Auto-ataque / autocombate / AFK farming** (Siege of Midgard, CruelRO, RetRO, AmberRO, PHRO, OldschoolRO): na
  pré-renovação clássica desagrada os puristas e infla a economia. Se um dia entrar, só no modelo ZoeRO
  (poucas horas, EXP e drop reduzidos), já anotado na pesquisa anterior.
- **Comprar atributos** (Ragnalothus: +1 em status por 500kk + VIP): poder pago, contradiz o "sem P2W".
- **Cassino de Comodo, Bolsa de Ações, gacha de chapéus/asas** (Ragnalothus, Cozy): aposta com risco legal no Brasil.
- **Passe de batalha** (HoneyRO, OldschoolRO, DarkRO): normalmente vendido; se um dia existir, só grátis.
- **Aprendiz que usa qualquer skill/equipamento**, **começar no nível 200**, **ASPD 190 / cast grátis com 150 DEX**:
  mudam o jogo clássico; fora do perfil do RagnaVerse.
- **Pesca e mineração**: comuns, mas são conteúdo custom grande sem ganho claro para um 99/70 clássico.

## 6. Ordem sugerida

1. Loja dos Pontos Online (1) — fecha algo que já está no ar.
2. Conferir os nativos (2, 3, 4, 13) e liberar `@duel` (5) junto com os outros comandos no próximo restart.
3. Mapas de EXP / Masmorra do Dia (8) e Legado da conta (9): baratos, reaproveitam ROTD e Corrida 99.
4. Chapeleira (10) e Reciclador (11), **depois das rates definitivas** (preços dependem delas).
5. O resto, quando houver público.

Regra de sempre (CLAUDE.md, regra 5): nada daqui aparece no site antes de estar ligado e testado no jogo.

---

## 7. Fontes

Servidores: [Ragnalothus](https://ragnalothus.github.io/) ([Legado](https://ragnalothus.github.io/sistemas/legado/),
[Login diário](https://ragnalothus.github.io/sistemas/login-diario/), [Mergulho](https://ragnalothus.github.io/sistemas/mergulho/),
[Duelo de Cartas](https://ragnalothus.github.io/sistemas/duelo-cartas/),
[Reciclador e Atributos](https://ragnalothus.github.io/sistemas/reciclador-e-atributos/),
[Mapas de EXP](https://ragnalothus.github.io/sistemas/mapas-exp/), [Chapeleira](https://ragnalothus.github.io/sistemas/chapeleira/),
[Facções](https://ragnalothus.github.io/sistemas/faccoes/)),
[Cozy Ragnarok](https://cozy-ragnarok.gitbook.io/cozy-ragnarok-docs/server-features),
[Siege of Midgard](https://siege-of-midgard-ro.gitbook.io/wiki-smro/basic-information/server-features),
[ZoeRO](https://zoero.gitbook.io/zoe-ragnarok-online), [RetRO](https://ragnaworld-network.gitbook.io/wiki-ragnaworld-network/retro-server/general-information/server-information),
[Ymir RO](https://ymir-ragnarok-online.gitbook.io/ymir-ro), [CruelRO](https://cruel-ro.gitbook.io/wiki),
[AmberRO](https://amber-ro.gitbook.io/), [PHRO](https://philippines-ragnarok-online.gitbook.io/phro).

Listagens: [gametop.gg](https://gametop.gg/blog/top-10-best-ragnarok-online-private-servers-in-2026) (HoneyRO, iRis,
Sakura-RO, Midgard Tales), [nostalgic.gg](https://nostalgic.gg/en/blog/best-ragnarok-online-pre-renewal-private-servers-en),
[bestgames.to](https://ragnarok.bestgames.to/new-servers), [mutop100](https://www.mutop100.com/ragnarok-online/3185-neonro-classic-pre-renewal-99-70).

Código: [rAthena](https://github.com/rathena/rathena) (`npc/custom/warper.txt`, `resetnpc.txt`, `card_remover.txt`,
`npc/custom/quests/questboard.txt`), [função de costume (Racaae, fórum rAthena)](https://rathena.org/board/profile/5055-racaae/content/?type=forums_topic_post),
[World Boss Event (fórum rAthena)](https://rathena.org/board/topic/122335-quests-games-world-boss-event/).

Não foi possível ler: iRis (irisro.net 404, wiki sem DNS) e HoneyRO (sem DNS nesta sessão).
