# Índice de `ragnarok-vps/`

Scripts e módulos para a **VPS Windows Server 2022**. Esta pasta **não é publicada** (o Caddy responde 404).
Na VPS use os `.ps1`. Os `.sh` são do plano antigo (Ubuntu) e servem só de referência.
Antes de rodar qualquer instalador: ele faz backup e aceita `-Restaurar` (veja o cabeçalho de cada um).
Detalhes técnicos e histórico das fases: `windows-rathena.md`. Mudanças feitas pelo sócio: `GUIA-MUDANCAS.md`.

## Operação do dia a dia
| Arquivo | Para quê |
|---|---|
| `auto-deploy.ps1` | Atualiza o site a partir da `main` (tarefa agendada a cada 5 min; `-Instalar`). Nunca reinicia serviço. |
| `registrar-mudancas.ps1` | Tira fotos antes/depois e relatório das mudanças no servidor (`-Antes`, `-Depois`, `-Restaurar`). |
| `atalhos/` | Quatro `.bat` do sócio: antes de mexer, ativar NPCs, terminei de mexer, desfazer. |
| `enable-drop-log.ps1` | Liga o log de drops raros e de zeny. |
| `diagnostico-sistemas.ps1` | Só lê: mostra o que dos sistemas nativos do rAthena está ligado ou desligado. |
| `verificar-mapas-cliente.ps1` | Roda no **PC do jogador**, não na VPS: confere se o cliente tem os mapas da BG. |
| `inventario-servidor-antigo.ps1` | Inventário do servidor antigo, para decidir o que portar. |

## FluxCP (painel) e dados do site
| Arquivo | Para quê |
|---|---|
| `install-flux-theme.ps1` | Tema do RagnaVerse no FluxCP. |
| `install-flux-wiki.ps1` | Módulo Wiki (arquivos em `fluxcp-wiki/`). |
| `install-flux-rankings.ps1` | Módulo Rankings (`fluxcp-rankings/`). |
| `install-flux-fase2.ps1`, `install-flux-fase3.ps1` | Módulos extras: Mapas, Mercado, Drops raros (`fluxcp-fase2/`). |
| `install-flux-bg.ps1` | Wiki e ranking da Battleground, só dos modos testados (`fluxcp-bg/`). |
| `fluxcp-import-schemas.ps1` | Importa as tabelas do FluxCP. |
| `import-item-mob-db.ps1` | Preenche o banco de itens e de monstros do painel. |
| `gerar-mvps-json.ps1` | Gera `data/mvps.json` (respawn dos MVPs) a partir dos scripts do rAthena. |

## Jogo: sistemas e NPCs
| Arquivo | Para quê |
|---|---|
| `install-npcs.ps1` | Liga os NPCs do repositório (`server/npc`) ao rAthena. |
| `install-vip.ps1` | VIP: ticket na Loja de Cash, bônus e Sala VIP. |
| `install-eventos.ps1` | Eventos automáticos e agenda. |
| `install-bg.ps1`, `install-bg-antiga.ps1` | Battleground (a antiga é a Extended Battleground). |
| `install-attendance.ps1` | Check-in diário (Attendance) com prêmios modestos; depois, `@reloadattendancedb` no jogo. |
| `install-casas.ps1` | Casas de aluguel (Prontera Lado B a G); os mapas também precisam estar no cliente. |
| `install-desafio-real.ps1`, `install-invasao-mvp.ps1`, `install-ponto-quente.ps1`, `install-tesouro-perdido.ps1` | Criam as tabelas desses eventos no banco `ragnarok` (idempotentes; os NPCs vêm de `server/npc`). Páginas do site: `desafio-real`, `invasao-mvp`, `ponto-quente`, `tesouro-perdido`. |
| `install-mvp-ranking.ps1`, `install-pvp-ranking.ps1` | Criam as tabelas dos rankings de MVP e de PvP (usadas pelos NPCs e pelo site). |
| `install-utilidades.ps1` | NPCs de comunidade e de GM; copia scripts de `C:\ragnaverse\npcs\utilidades` (fora do repositório). |

## Cliente e jogar no navegador
| Arquivo | Para quê |
|---|---|
| `install-robrowser.ps1` | roBrowserLegacy em `/jogar/` (sem argumento só faz diagnóstico). |
| `install-zrenderer.ps1` | zrenderer: personagem real do jogo no site (campeões da home e pódio do Ranking de MVP). |

## Plano antigo (Ubuntu), só referência
`apply-all.sh`, `fix-db-tables.sh`, `fix-fluxcp-slash.sh`, `fix-rathena-sql.sh`, `fluxcp-import-schemas.sh`,
`import-item-mob-db.sh`, `install-backup.sh`, `install-flux-theme.sh`, `install-fluxcp.sh`, `install-npcs.sh`,
`install-rathena.sh`, `install-site.sh`, `install-ssl.sh`, `install-systems.sh`, `rebuild-rathena-prere.sh`.
Não rodam na VPS Windows. Cada um tem equivalente `.ps1` acima, ou já foi feito à mão (ver `windows-rathena.md`).

## Outras pastas
`previews/` guarda imagens de pré-visualização das páginas (uma delas passa de 2 MB).

## Convenções
- Instalador novo: `.ps1`, com backup e `-Restaurar`, e entra neste índice no grupo certo.
- Nada aqui pode conter senhas, `conf\import`, `config\` do FluxCP ou dumps.
