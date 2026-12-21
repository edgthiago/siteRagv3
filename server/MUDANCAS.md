# Histórico de mudanças no servidor

Resumo do que foi mexido no rAthena (NPCs, eventos, sistemas, rates). Uma entrada por sessão, a mais nova no topo.
Como registrar: `ragnarok-vps/GUIA-MUDANCAS.md`. Detalhes completos (arquivos antes/depois) ficam na VPS em `C:\backups\mudancas\<data_hora>\`.
Nunca coloque senhas aqui: o repositório é público.

## 2026-12-21 — Eventos que não começavam sozinhos, ROTD travado e prêmios em Poring Coin (Claude da VPS)
- Achado no `map-server.err.log` (155 erros desde o restart de 17/12). A correção estava pronta desde 14/12 na branch `claude/corrige-erros-emulador`, que nunca virou PR; foi trazida para a `main` atual.
- **Ponto Quente, MVP vs MVP, Invasão de MVP, Tesouro Perdido e Desafio Real**: `strcharinfo(0)` sem jogador encerrava o script, então **nenhum começava sozinho no horário** (só com o comando de GM). Últimas edições no banco: 14/12.
- **ROTD**: com um único vencedor no leilão o `rand(1)` dava erro e encerrava o script antes de zerar os lances; a raça ficou **travada em Morto-vivo** e o erro se repetia a cada hora.
- **Prêmios em Poring Coin** (os cinco eventos, rankings de MVP e de PvP, Corrida 99 com prêmios): o nome `Poring_Coin` não vale como item neste rAthena (virava item 0) e **o prêmio não saía**. Trocado pelo id 7539.
- Mesma correção aplicada nas cópias provisórias que rodam fora do repositório (`npc\custom\ragnaverse-rankmvp`, `ragnaverse-pvprank` e `ragnaverse-teste\corrida99.txt`), com backup `.bak-poringcoin-20261221`.
- Vale depois de um `@reloadscript`.

## 2026-12-21 — Teste isolado dos seis sistemas novos e cinco correções (Claude da VPS)
- Os seis scripts (sono, praças, caça, loja de pontos, mapas de EXP, legado) continuam **DESLIGADOS**. Foram carregados no map-server de teste isolado (`C:\rathena-ebg`, porta 5199, sem tocar no jogo): zero erros na carga e na execução. Falta só o teste com jogador (roteiros em `docs/teste-idle.md` e `docs/teste-loja-mapas-legado.md`).
- **Legado** (`legado.txt`): o evento `OnPCStatCalcEvent` não existe no rAthena da VPS, então nenhum bônus seria aplicado. Trocado por `bonus_script` (um por família, refeito a cada login).
- **Sono** (`dormir.txt`): na VPS `@afk` e `@autotrade` disparam o logout do script (`at_logout_event: yes`); quem ficasse assim numa cidade ganharia EXP de sono. Agora o script ignora esses casos.
- **Loja de Pontos** (`loja_pontos.txt`): a célula 150,204 de Prontera é parede; o NPC foi para **149,204**.
- **Caça automática** (`caca_auto.txt`): monstro morto que vai renascer continuava contando como alvo (até 20 s parado depois de cada morte) e monstro com muita vida era abandonado no meio da luta. Agora o script olha a vida do alvo.
- **Mapas de EXP** (`mapas_exp.txt`): em grupo grande a parte de cada um podia ser 0 e gravar erro no log a cada monstro.

## 2026-12-21 — Loja dos Pontos, Mapas de EXP e Legado da conta escritos, ainda DESLIGADOS (Claude do GitHub)
- Os três primeiros da ordem sugerida em `docs/pesquisa-sistemas-2026-12.md`. Nenhum foi testado no jogo: estão comentados em `server/npc/ativos.txt`. Preços e bônus confirmados pelo dono em 21/12/2026. Roteiro de teste: `docs/teste-loja-mapas-legado.md`.
- **Loja dos Pontos Online** (`server/npc/loja_pontos.txt`): os pontos por hora jogada viram consumíveis (Poring Coin, Manual de Combate, Chiclete, pergaminhos...). NPC em Prontera 149,204 (era 150,204, que é parede) e `@lojapontos`. Preços confirmados pelo dono em 21/12/2026.
- **Mapas de EXP do dia** (`server/npc/mapas_exp.txt`): à meia-noite sorteia 3 mapas (até 45, 45 a 75, 75 a 99) com +25% de EXP. `@mapexp` mostra. Soma com a Raça do Dia.
- **Legado da conta** (`server/npc/legado.txt`): cada classe que chega ao 99 dá um bônus pequeno (ex.: Cavaleiro, HP +2%) a todos os personagens da conta. `@legado` lista. Usa a tabela da Corrida ao 99.
- Para ligar (depois do teste): tirar o `#` da linha em `server/npc/ativos.txt`, atalho "2 - Ativar NPCs" e `@reloadscript`.

## 2026-12-21 — Três sistemas "idle" escritos, ainda DESLIGADOS (Claude do GitHub)
- Pedido do dono, inspirado num anúncio de servidor idle. Nenhum foi testado no jogo: os três estão comentados em `server/npc/ativos.txt`. Roteiro de teste: `docs/teste-idle.md`.
- **Dormir e ganhar EXP** (`server/npc/dormir.txt`): sair do jogo numa cidade faz o personagem dormir; ao voltar, ganha 10% da barra do nível por hora fora, no máximo 8 horas (decisão do dono). Um personagem por conta; não passa do 99/70; `@dormir` explica.
- **Praças de EXP e de Zeny** (`server/npc/pracas.txt`): mapas `guild_vs4` e `guild_vs5`, NPC em Prontera 146,204, `@praca exp|zeny|sair`. Valores confirmados pelo dono em 21/12/2026: 20% da barra por hora, 500 zeny por minuto, 120 minutos por dia em cada praça.
- **Caça automática** (`server/npc/caca_auto.txt`): `@cacar` liga/desliga o ataque sozinho no mapa, só online, sem MVP e sem roubar monstro. Limite confirmado pelo dono em 21/12/2026: 120 minutos por dia. Feito só com script, sem recompilar.
- **VIP** (decisão do dono, 21/12/2026): 10% a mais de EXP e de zeny nas praças e 10% a mais de tempo de caça automática (132 min por dia). O sono com EXP é igual para todos.
- Para ligar (depois do teste): tirar o `#` da linha em `server/npc/ativos.txt`, atalho "2 - Ativar NPCs" e `@reloadscript`.

## 2026-12-14 — Prêmios e preços em zeny ajustados às rates 50x/50x/20x
- Decisão do dono: MVP vs MVP e Guerra de MVPs com aposta de 50.000z e prêmio de 250.000z (antes 300.000z e 1.500.000z). Arquivos: `server/npc/mvpvsmvp.txt`, `server/npc/guerra_mvp.txt` (este continua desligado) e o comentário em `server/npc/ativos.txt`. Para valer: `@reloadscript` ou restart do map-server.
- Fora do Git (scripts de terceiros, na VPS): Sortudo paga 1.000.000z (antes 10.000.000z), Tarô 50.000 a 100.000z (antes 500.000 a 1.000.000z), Refinador +10 VIP 100.000.000z (antes 1.000.000.000z), Invocador de MVP VIP 5.000.000z (antes 10.000.000z). ROTD mantido. EXP de MVP e de quests 50x (antes 1000x).

## 2026-12-14 — Rates 50x/50x/20x e EXP do ROTD corrigida
- Decisão do dono: EXP base/classe 50x, drop 20x (comuns e MVP), carta ~0,5% (mini-chefe ~0,3%, MVP ~0,1%, teto 5%). Antes: 1000x/1000x, drop 10000x. Em `conf\import\battle_conf.txt` (fora do Git); backup `battle_conf.txt.bak-rates50x-20261214-1455` e zip `C:\backups\rates50x-20261214.zip`. Map-server reiniciado às 14:56.
- ROTD: o bônus multiplicava a EXP pela rate duas vezes (o rAthena já guarda a EXP dos monstros multiplicada). Com 1000x dava 1000 vezes a EXP normal; agora dá os +100% prometidos. Arquivo: `server/npc/rotd.txt`. Para valer: `@reloadscript` ou restart do map-server.

## 2026-12-06 — MVP morto continua morto depois de reiniciar o servidor
- Antes, todo restart do map-server fazia todos os MVPs nascerem na hora. Agora o servidor grava a morte de cada MVP (mapa, posição, hora e quem matou) e, ao subir, só deixa nascer quem já cumpriu o tempo de respawn; os outros esperam o tempo que faltava e a lápide é refeita no mesmo lugar.
- Lápide do MVP aparece em 1 segundo (antes, 9): `mvp_tomb_delay: 1000` em `conf\import\battle_conf.txt` (fora do Git).
- Mudança no código C++ do map-server (patch de terceiros adaptado; fica fora do repositório, no branch local `ebg` da VPS). Executável antigo guardado em `C:\backups\mvpspawn-antes`.
- Para valer: map-server reiniciado em 06/12 (testado em jogo). O efeito aparece a partir do restart seguinte a uma morte de MVP.

## 2026-12-05 — Evento MVP vs MVP corrigido e ligado
- Dois MVPs sorteados entre todos os do servidor (49) lutam em quiz_01; jogadores entram com @mvpjoin e apostam com @mvpbet (300.000z; acerto paga 1.500.000z; empate devolve). Automatico 16h e 20h, nunca durante WoE ou Dice. GM: @mvpstart (e @mvpstart forcar ignora a WoE).
- Arquivos: server/npc/mvpvsmvp.txt, server/npc/ativos.txt. Para valer: @reloadscript.
- Como desligar: comentar a linha em server/npc/ativos.txt e @reloadscript.

## 2026-12-06 — Aviso de MVP no jogo (@avisomvp)
- Quem MATA um MVP no mapa onde ele nasce marca o horario sozinho. Com @avisomvp ligado, so essa pessoa recebe a mensagem (5 min antes e quando pode renascer). Ninguem mais ve. @avisomvp lista / limpar; GM 99: @avisomvp teste. Marcacoes somem no reinicio do servidor (os MVPs renascem). Nao conta MVP de evento.
- Arquivos: server/npc/aviso_mvp.txt, server/npc/aviso_mvp_dados.txt (gerado por ragnarok-vps/gerar-mvps-json.ps1), server/npc/ativos.txt.
- Para valer: @reloadscript.
- Como desligar: comentar as duas linhas em server/npc/ativos.txt e @reloadscript.

## 2026-12-06 — Auxiliar de Caixas Premium (abrir_caixas)
- NPC na Sala VIP (quiz_02 346,386) abre todas as caixas de um tipo de uma vez (Velha Caixa Azul, Velha Caixa Roxa, Caixa de Presente; nomes em portugues). Corrigido o travamento do servidor antigo: abre em lotes de 10 com pausa entre eles e confere peso (90%) e espaco so entre lotes. Itens saem pelo mesmo grupo da caixa real.
- Arquivos: server/npc/abrir_caixas.txt, server/npc/ativos.txt.
- Para valer: @reloadscript.
- Como desligar: comentar a linha em server/npc/ativos.txt e @reloadscript.

## 2026-12-13 — Corrida ao 99 (registro para o ranking do site) ligada
- NPC invisivel que grava quando cada personagem chega ao nivel de base 99 (tabela `corrida99`, criada sozinha no OnInit). O site mostra em /rankings.html.
- Nao e o NPC "Corrida 99" com premios (esse ainda esta em teste numa copia fora do repo); os dois rodam juntos sem conflito (nomes e dados diferentes).
- Arquivos: server/npc/corrida99.txt, server/npc/ativos.txt.
- Para valer: @reloadscript.
- Como desligar: comentar a linha em server/npc/ativos.txt e @reloadscript.

## 2026-12-13 — Arena PvP + Ranking PvP ligados
- Arena PvP (NPC em Prontera 159,192 e na Sala VIP; @arena, @pvpsair, @rankingpvp), estatuas Top 3 em Prontera 184,162-170 e premio mensal por RODEX (GM: @fecharrankingpvp). Tabelas criadas com ragnarok-vps/install-pvp-ranking.ps1.
- Antes rodava como copia de teste (C:\rathena\npc\custom\ragnaverse-teste); essa copia e a da Curandeira sairam do bloco de teste do scripts_custom.conf (eram identicas as da main). So a Corrida 99 com premios continua em teste.
- Arquivos: server/npc/pvp_ranking.txt, server/npc/ativos.txt. Wiki do painel atualizada com install-flux-wiki.ps1 (lista de comandos).
- Para valer: @reloadscript ou reinicio do map-server.
- Como desligar: comentar a linha em server/npc/ativos.txt e @reloadscript.

<!-- Modelo:
## AAAA-MM-DD — título curto (quem fez)
- O quê / como funciona para o jogador (horário, prêmio, onde fica o NPC).
- Arquivos: server/npc/arquivo.txt; conf\import\battle_conf.txt (fora do Git).
- Para valer: @reloadscript / reinício do map-server em DD/MM HH:MM.
- Como desligar: comentar a linha em server/npc/ativos.txt e @reloadscript.
- Relatório na VPS: C:\backups\mudancas\AAAA-MM-DD_HHMM\relatorio.txt
-->
