# Histórico de mudanças no servidor

Resumo do que foi mexido no rAthena (NPCs, eventos, sistemas, rates). Uma entrada por sessão, a mais nova no topo.
Como registrar: `ragnarok-vps/GUIA-MUDANCAS.md`. Detalhes completos (arquivos antes/depois) ficam na VPS em `C:\backups\mudancas\<data_hora>\`.
Nunca coloque senhas aqui: o repositório é público.

## 2026-12-05 — Evento MVP vs MVP corrigido e ligado
- Dois MVPs sorteados entre todos os do servidor (49) lutam em quiz_01; jogadores entram com @mvpjoin e apostam com @mvpbet (300.000z; acerto paga 1.500.000z; empate devolve). Automatico 16h e 20h, nunca durante WoE ou Dice. GM: @mvpstart (e @mvpstart forcar ignora a WoE).
- Arquivos: server/npc/mvpvsmvp.txt, server/npc/ativos.txt. Para valer: @reloadscript.
- Como desligar: comentar a linha em server/npc/ativos.txt e @reloadscript.

<!-- Modelo:
## AAAA-MM-DD — título curto (quem fez)
- O quê / como funciona para o jogador (horário, prêmio, onde fica o NPC).
- Arquivos: server/npc/arquivo.txt; conf\import\battle_conf.txt (fora do Git).
- Para valer: @reloadscript / reinício do map-server em DD/MM HH:MM.
- Como desligar: comentar a linha em server/npc/ativos.txt e @reloadscript.
- Relatório na VPS: C:\backups\mudancas\AAAA-MM-DD_HHMM\relatorio.txt
-->
