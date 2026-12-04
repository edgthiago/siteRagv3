# Pesquisa de concorrentes: Ragnarok Pré-Renovação 99/70 (dez/2026)

Pesquisa feita em 03/12/2026 para tirar ideias para o RagnaVerse (Pré-Renovação 99/70, rates 1x/1x/1x,
cliente 2022-04-06, sem VIP, sem doações, sem eventos agendados).

**Como ler:** os dados de cada servidor vêm de anúncios escritos pelos próprios servidores (rankings de voto,
sites e wikis). Rates e datas **divergem entre fontes** em vários casos (MoonRO, EmperiumBR, AureumRO, Orion,
Anima). Nada aqui foi testado jogando. Use como mapa do mercado, não como verdade sobre cada servidor.

---

## 1. Resumo em 6 pontos

1. **O mercado BR está lotado de lançamentos em nov/dez 2026** (EmperiumBR 04/12, Frostgard 04/12, Ragnakross 06/12,
   Anima 11/12, Midgard Eternal 12/12...). Quase todos são **3x a 50x**, com sistemas customizados, RMT e Pix.
2. **Servidor 1x/1x/1x é nicho raro.** Na amostra BR só aparecem CapivaRO (1x, ep. 8), Ragna Kore (1x, mas com bot
   liberado) e blackRO (1x, full PvP). Lá fora: Fragment of Mignard, Janus Online, KokoRO, RO Kaizen.
   O RagnaVerse está num espaço pouco disputado no Brasil: **"clássico de verdade, em português, honesto"**.
3. **Em rate 1x, conforto (QoL) importa mais que conteúdo novo.** O que os servidores clássicos bem avaliados
   oferecem é: check-in diário, quadro de caça, @autoloot para todos, bônus de party, timers de MVP, anti-bot e
   regras claras. Quase tudo isso **já existe no rAthena** e só precisa ser ligado.
4. **"Sem P2W" virou slogan vazio.** Aparece em quase todos os anúncios, inclusive de servidores que vendem VIP com
   EXP/drop, passe de batalha, "Manual de Superfaturar" e itens de instância dobrada. **Honestidade verificável**
   (o site mostrar as rates reais lidas da configuração, como o RagnaVerse já faz) é um diferencial de verdade.
5. **Sites dos concorrentes se contradizem** (ex.: o mesmo servidor diz "inauguração 04/07", "servidor no ar" e
   "fase beta" em páginas diferentes; rates diferentes entre home e wiki). O RagnaVerse tem fonte única
   (`data/roadmap.json`, API ao vivo): manter isso é vantagem.
6. **Este PR já implementa as 2 ideias de maior retorno e menor risco**: Check-in diário e Missões de Caça
   (ambos desligados até o dono testar). Ver seção 6.

---

## 2. Quem é quem (amostra)

### Brasil (TopRagnarok BR, Portal Ragnarok)

| Servidor | Rates (anunciadas) | Episódio | Destaques anunciados |
|---|---|---|---|
| AureumRO | 5x/3x/1x (ou 3x) | 13.1/13.3 | MVPs reformulados (drop por contribuição), ROTD, monstros campeões, coleção de cartas, WoE com prêmio em Pix, VIP por voto **e** vendido, loja de cash grande |
| Edda World | 10x/10x/2x | ? | Mundo vivo (fendas, MVP global, mineração), cartas viram runas |
| MoonRO | multirate 1x/25x/50x | ? | Rankings PvP/MVP/BG com prêmio mensal, conquistas, loja MVP, WoE 3x/semana, RMT liberado |
| EmperiumBR | rate por personagem 5x/3x/1x | ? | Recompensa diária, "corrida 99" com R$ 1.000 em Pix |
| Midgard Eternal | 40x/40x/20x | 13.2 | Rebalance de 19 classes, ROTD, ranking de MVP, BG |
| CapivaRO | **1x/1x/1x** | 8 (Hugel) | PK opcional com bônus, ROPs por quest |
| Tales of NewBRO | 3x/3x/9x | 12 | Bestiário com prêmios, conquistas, passe de batalha, casa de leilão |
| Projeto Éden | 1x (+20% drop)/3x/5x | ? | História em capítulos, refino seguro até +7, pacote iniciante 1-90 |
| Orion Online | 3x/3x/2x | 13.3 | Facções, troca de materiais de chefe por equipamentos |
| FuryRO | 3.5x | ? | Sem customs, sem healer/teleporte/reset; VIP só EXP+armazém; joga no navegador |
| NeonRO | 10x/10x/5x | ? | Kit grátis, passe F2P, recompensa por tempo online, quadro de caça, eventos automáticos |

### Internacionais (ratemyserver, wikis)

| Servidor | Rates | Lição principal |
|---|---|---|
| Talon Tales (desde 2007) | 8x/8x/3x | **Longevidade** é o maior selo de confiança: "18 anos no ar" |
| Project R | 5x/5x/5x | 3 world bosses diários, Siege 12x12, King of Emperium |
| ArkAngelRO | 25x/25x/**1x** | Drop 1x com EXP alta; PK liga no mapa de MVP enquanto ele está vivo; máx. 2 clientes |
| iRis | 3x/3x/3x | **Sem GM e logs públicos**, BG com ranking Elo, tradução de chat |
| Ymir RO | 5x/5x/1x (ep. 5) | Sem doação nenhuma; ações da equipe registradas; GM não joga |
| Cozy Ragnarok | (mid) | Eventos 100% automáticos em rodízio (Cluckers, Disguise, Last Man Standing, Mushroom, Poring) |
| ZoeRO | 7x/7x/3x | Auto-ataque 3 h/dia **com EXP −30% e drop −50%** (conforto sem inflacionar) |
| TitanRO | 5x/5x/5x | Check-in conta "1 dia a cada 50 abates" (evita login-e-sai) |
| The Ragnarok Classic | 5x | Ranking de MVP com pontos e loja, Missão de Caça (cooldown 2 h), boost de EXP a cada 2 sábados |

---

## 3. O que quase todo concorrente promete

1. "Sem P2W" (mesmo com VIP pago, passe de batalha, loja de cash).
2. RMT "seguro" via Pix (mais da metade dos BR).
3. Anti-cheat Gepard (pago) e/ou Odin.
4. Rate escolhível por personagem.
5. Prêmio em dinheiro: "Corrida 99" (R$ 1.000 a 2.500) e WoE premiada.
6. Instâncias exclusivas, world boss, monstros campeões, ROTD (raça do dia).
7. Passe de batalha, bestiário, conquistas.
8. VIP por voto em top-lists.
9. Rankings de MVP/PvP/BG com prêmio mensal.
10. Site com contador online, recorde, horário do servidor, contagem regressiva, página de voto.

---

## 4. Onde o RagnaVerse pode ganhar

| Diferencial | Por quê | O que já temos |
|---|---|---|
| **Clássico 1x em português** | Quase ninguém no BR faz isso a sério | Servidor 1x/1x/1x rodando, site e painel em PT |
| **Honestidade verificável** | Concorrentes se contradizem; "sem P2W" virou slogan | Rates lidas ao vivo da configuração; roadmap de fonte única; regra 5 do CLAUDE.md |
| **Transparência pública** | iRis e Ymir usam isso como selo | Página "Drops raros" já mostra logs reais |
| **Banco de dados e mercado no site** | A maioria não tem banco de itens, mapas ou busca de lojas no site | Banco de itens/monstros/mapas, Mercado, Rankings |
| **Conforto sem inflação** | Em 1x o jogador cansa fácil; QoL é o que segura | Falta ligar (seção 6) |

---

## 5. O que NÃO copiar

- **RMT com Pix, prêmio em dinheiro, "Corrida 99" paga**: cria obrigação financeira e risco jurídico/fiscal;
  com dois jogadores hoje não faz sentido.
- **Mecânicas de aposta** (um servidor anuncia "Tigrinho de Encantamentos"): risco legal no Brasil.
- **VIP que vende EXP/drop, passe de batalha pago, itens de poder na loja**: contradiz o "sem P2W".
- **Anunciar o que não existe** (eventos, Discord, VIP): regra 5 do projeto. Todo item abaixo só vai para o site
  depois de ligado e testado.
- **Contradições entre páginas**: manter tudo saindo de uma fonte (API, `roadmap.json`, `site-config.js`).

---

## 6. Ideias priorizadas (com como implementar)

Legenda de esforço: **P** pequeno (horas), **M** médio (1-2 dias), **G** grande.

### P0: feito neste PR (desligado até o dono testar)

| Ideia | Onde | Como ligar | Reinicia? |
|---|---|---|---|
| **Check-in diário** (attendance nativo do rAthena) | `ragnarok-vps/install-attendance.ps1` | Rodar o script na VPS, depois `@reloadattendancedb` no jogo | Não |
| **Missões de Caça** (quadro diário, PT-BR, faixa de nível, zeny calibrado para 1x) | `server/npc/missoes_caca.txt` | Tirar o `#` em `server/npc/ativos.txt`, rodar `ragnarok-vps/install-npcs.ps1`, `@reloadscript` | Não |
| Instalador de NPCs para Windows | `ragnarok-vps/install-npcs.ps1` | Porta do `install-npcs.sh` (que era só Linux) | Não |
| Roadmap com planos reais | `data/roadmap.json` | Já vale ao publicar (itens como "planejado") | Não |

Detalhes do **Check-in**: o rAthena já tem o sistema ligado (`feature.attendance: on`, permissão `attendance` no
grupo Player), mas a tabela da pré-renovação vem vazia, por isso a janela nunca aparece. O script grava 20 prêmios
por mês (dez/2026 a jun/2027), só consumíveis (asas, poções, Manual de Combate, Chiclete; dia 20 = Caixa Azul
Antiga). Contador por conta, prêmio pelo correio do jogo (RoDEX).

Detalhes das **Missões de Caça**: adaptado do script oficial `npc/custom/quests/hunting_missions.txt`. Mudanças:
textos em português **sem acentos** (o cliente mostra acento UTF-8 como símbolo estranho), monstros na faixa
de ±10 níveis do personagem, zeny com multiplicador 3 em vez de 60 (o original pagava ~2 milhões por missão,
o que quebraria a economia 1x), loja de pontos com consumíveis. Usa a tabela `mob_db` que o painel já usa.

> Atenção: `server/npc/evento_pvp.txt` usa acentos nos textos do jogo. Antes de ligá-lo, teste se aparecem
> certos no cliente; se não, tire os acentos das falas (`mes`).

### P1: rápido, só configuração ou wiki (esforço P)

1. **Comandos de conforto para todo jogador.** Hoje o grupo 0 só tem `@changedress` e `@resurrect`. Quase todos
   os concorrentes liberam: `@autoloot`, `@alootid`, `@autoloottype`, `@noks`, `@showexp`, `@whodrops`, `@mi`,
   `@time`, `@autotrade`. Fazer em `C:\rathena\conf\groups.yml` (grupo `Id: 0`, bloco `Commands`), com backup, e
   **conferir a wiki de comandos** do site para bater com a realidade. Pede restart do map-server (avisar antes).
2. **Conquistas** (`feature.achievement: on` já é padrão; a pré-renovação tem 536 conquistas no `achievement_db.yml`).
   Só falta testar no cliente e documentar na wiki. Se funcionar: item do roadmap vira "concluído".
3. **Bônus de party** (`conf/battle/party.conf`, `party_even_share_bonus`): concorrentes dão +10% a +15% por membro.
   Em 1x ajuda muito quem joga em dupla (o caso de hoje). Pede restart.
4. **Página "Regras"** no site (clientes por pessoa, bot, RMT, conduta da equipe). Ymir e iRis mostram que regra
   clara e "GM não joga" passam confiança. Decidir as regras antes de abrir ao público.
5. **"Zeny em circulação" e "horário do servidor"** na home (AureumRO mostra). Nova chave no `endpoint=status`
   (`SELECT SUM(zeny) FROM char` + banco, excluindo grupos da equipe, com o cache de 10 s que já existe).

### P2: médio (esforço M)

6. **Timer de MVPs no site.** Ler `mvplog` (já ligado por `enable-drop-log.ps1`, pendência 3) + tempo de respawn de
   cada MVP nos arquivos de spawn (`npc\pre-re\mobs\...`, o módulo Mapas já lê esses arquivos). Mostrar "morto há X,
   volta entre Y e Z". Muito pedido em servidores clássicos.
7. **Ranking de MVP com pontos e loja** (modelo The Ragnarok Classic: 1 ponto por MVP, bônus por MVP difícil,
   troca por consumíveis). Script com `OnNPCKillEvent` + `getmonsterinfo(killedrid, MOB_MVPEXP)`; ranking também no site.
8. **Eventos automáticos** em rodízio, sem GM online (modelo Cozy): o rAthena traz `npc/custom/events/` (`cluckers.txt`,
   `mushroom_event.txt`, `disguise.txt`, `devil_square.txt`, `mvp_ladder.txt`). Traduzir, testar e só então reativar o
   bloco "Próximos eventos" da home (hoje comentado, corretamente).
9. **Fim de semana com bônus** (ex.: sábado 1x→1,5x) com anúncio global. Script de `setbattleflag` em horário fixo (há
   modelo em `npc/custom/etc/floating_rates.txt`). A API já lê rates da configuração; precisaria ler a rate do momento
   para não mostrar número errado no site.
10. **Check-in "ativo"** (ideia TitanRO): só conta o dia depois de N abates. Exige script próprio em vez do attendance
    nativo; avaliar depois de ver se o nativo é abusado.

### P3: quando houver público (Fase 4 do roadmap)

11. **Votação em top-lists** com pontos no jogo (TopRagnarok BR, Portal Ragnarok, ratemyserver). Página `/votar` no
    painel + NPC de troca. Só faz sentido com o servidor divulgado e com domínio.
12. **Battlegrounds** (Flavius, Tierra, KVM já vêm no rAthena e `feature.bgqueue: on`): precisam de pelo menos 2
    times; divulgar só quando houver gente.
13. **WoE com agenda fixa** + contagem regressiva no site (já previsto na Fase 4).
14. **Anti-bot.** Gepard é pago. Gratuito: o rAthena tem sistema de captcha (`db\captcha_db.yml`); verificar se o
    cliente 2022-04-06 suporta. E regra de no máximo 2 clientes por pessoa.
15. **Auto-ataque limitado** (modelo ZoeRO: poucas horas por dia, com EXP e drop reduzidos). Só se o público pedir;
    em servidor 1x clássico pode desagradar os puristas.

---

## 7. Checklist para o dono (na VPS)

- [ ] `.\ragnarok-vps\install-attendance.ps1` e, no jogo, `@reloadattendancedb`. Logar com conta comum e ver se a
      janela de check-in abre e se o prêmio chega no correio.
- [ ] Tirar o `#` de `missoes_caca.txt` em `server\npc\ativos.txt`, rodar `.\ragnarok-vps\install-npcs.ps1` e
      `@reloadscript`. Pegar uma missão com personagem nível baixo e outro alto; conferir se os monstros fazem sentido.
- [ ] Ver se o menu de Conquistas abre no cliente.
- [ ] Decidir quais comandos o jogador comum ganha (P1.1) e o bônus de party (P1.3); os dois pedem restart do map-server.
- [ ] Só depois de testado: atualizar wiki e mudar os itens do `roadmap.json` para "concluido".

---

## 8. Fontes

Rankings: [TopRagnarok BR](https://www.topragnarok.com.br/), [TopRagnarok EN](https://topragnarok.com/en/),
[Portal Ragnarok](https://portalragnarok.com/), [ratemyserver](https://ratemyserver.net/),
[bestgames.to](https://ragnarok.bestgames.to/), [mutop100](https://www.mutop100.com/best-ragnarok-online-private-servers-november-2026),
[rankedprivateservers](https://rankedprivateservers.com/blog/best-ragnarok-online-private-servers).

Servidores: [AureumRO](https://aureumro.com/) e [wiki](https://wiki.aureumro.com/),
[TitanRO wiki](https://wiki.titanro.net/view/TitanRO_Wiki:About), [Cozy Ragnarok](https://cozy-ragnarok.gitbook.io/cozy-ragnarok-docs/),
[Ymir RO](https://ymir-ragnarok-online.gitbook.io/ymir-ro), [Arunafeltz](https://arunafeltz.gitbook.io/arowikimr),
[ZoeRO](https://zoero.gitbook.io/zoe-ragnarok-online), [The Ragnarok Classic](https://the-ragnarok-classic-1.gitbook.io/wiki/server-features/mvp-ranking),
[PHRO Mission Board](https://philippines-ragnarok-online.gitbook.io/phro/guides/mission-board).

Oficial: [Canaltech: servidor LATAM](https://canaltech.com.br/games/ragnarok-online-celebra-1-ano-com-servidor-latam-gratis-e-suporte-em-portugues/)
(o oficial LATAM é Renovação, nível 250 e Classes 4: não disputa o mesmo público do 99/70).

Código: [rAthena](https://github.com/rathena/rathena) (`conf/battle/feature.conf`, `db/pre-re/attendance.yml`,
`npc/custom/quests/hunting_missions.txt`, `src/map/pc.cpp`, `src/map/atcommand.cpp`).

Não foi possível ler: ragnawicked.com.br (página montada por JavaScript), ragnafuture.com.br (bloqueado pela rede
da sessão) e o FAQ do r/RagnarokOnline (erro 502).
