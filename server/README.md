# server/

Customizações do rAthena, versionadas aqui. Na VPS, estas pastas são ligadas por
link simbólico ao rAthena (`scripts/link-rathena.sh`), então editar aqui = editar o servidor.

- `npc/custom/`  -> NPCs, eventos, warps (liste em `npc/scripts_custom.conf` do rAthena)
- `conf/import/` -> overrides de configuração (SEM senhas)
- `db/import/`   -> overrides de itens, mobs, skills etc.

Fluxo: editar -> `@reloadscript` no jogo -> testar -> `git commit` + `git push`.
Antes de mudanças grandes: snapshot da VPS no hPanel.
