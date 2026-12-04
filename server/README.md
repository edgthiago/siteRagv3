# server/

Scripts próprios do rAthena, versionados aqui. Não ficam acessíveis pela web (o Nginx bloqueia `/server/`).

- `npc/` -> ligada por junction a `C:\rathena\npc\ragnaverse` (a pasta `npc/custom` oficial não é tocada).
- `npc/ativos.txt` -> lista de quais NPCs carregam. Linha com `#` = desligado.

- `MUDANCAS.md` -> histórico do que foi mexido no servidor (ver `ragnarok-vps/GUIA-MUDANCAS.md`).

Aplicar na VPS (idempotente, não reinicia nada): atalho `2 - Ativar NPCs` ou `ragnarok-vps\install-npcs.ps1`, depois `@reloadscript` no jogo.
(`install-npcs.sh` é a versão do plano antigo em Ubuntu.)
Nunca coloque senhas ou tokens aqui: o repositório é público.
