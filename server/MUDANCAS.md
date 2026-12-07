# Histórico de mudanças no servidor

Resumo do que foi mexido no rAthena (NPCs, eventos, sistemas, rates). Uma entrada por sessão, a mais nova no topo.
Como registrar: `ragnarok-vps/GUIA-MUDANCAS.md`. Detalhes completos (arquivos antes/depois) ficam na VPS em `C:\backups\mudancas\<data_hora>\`.
Nunca coloque senhas aqui: o repositório é público.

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

<!-- Modelo:
## AAAA-MM-DD — título curto (quem fez)
- O quê / como funciona para o jogador (horário, prêmio, onde fica o NPC).
- Arquivos: server/npc/arquivo.txt; conf\import\battle_conf.txt (fora do Git).
- Para valer: @reloadscript / reinício do map-server em DD/MM HH:MM.
- Como desligar: comentar a linha em server/npc/ativos.txt e @reloadscript.
- Relatório na VPS: C:\backups\mudancas\AAAA-MM-DD_HHMM\relatorio.txt
-->
