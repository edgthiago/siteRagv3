# server/

Customizações do rAthena. Mantenha tudo em pastas de override para não conflitar
com atualizações do servidor base:

- `npc/custom/`  -> scripts de NPC, eventos, warps (carregue via `npc/scripts_custom.conf`)
- `conf/import/` -> overrides de configuração (sem senhas)
- `db/import/`   -> overrides de itens, mobs, skills etc.

O deploy copia estas pastas para o diretório do rAthena na VPS (variável `RATHENA_PATH`).
