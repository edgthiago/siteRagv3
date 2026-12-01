# server/

Scripts próprios do rAthena, versionados aqui. Não ficam acessíveis pela web (o Nginx bloqueia `/server/`).

- `npc/` -> ligada por link simbólico a `/home/ragnarok/rathena/npc/ragnaverse` (a pasta `npc/custom` oficial não é tocada).
- `npc/ativos.txt` -> lista de quais NPCs carregam. Linha com `#` = desligado.

Aplicar na VPS (idempotente, não reinicia nada): `bash ragnarok-vps/install-npcs.sh`, depois `@reloadscript` no jogo.
Nunca coloque senhas ou tokens aqui: o repositório é público.
