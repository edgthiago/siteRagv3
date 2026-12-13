---
name: publicar-site
description: Fluxo para publicar qualquer mudança no site do RagnaVerse (páginas .html, css/v2.css, js/, data/roadmap.json, sitemap, sw.js, módulos do FluxCP em ragnarok-vps/fluxcp-*, NPCs em server/npc). Use sempre que for alterar, corrigir, adicionar página ou texto do site e levar isso para o GitHub, mesmo que o pedido não fale em "publicar", "PR" ou "deploy" (ex.: "corrige o texto da página de eventos", "adiciona a página X", "atualiza o roadmap", "muda a cor do botão"). Cobre branch nova a partir da main, checagens antes do PR (CACHE_NAME, menu, sitemap, segredos, verificar-site.py), o texto do PR e o que fica para o dono fazer na VPS.
---

# Publicar mudança no site do RagnaVerse

O site vai do GitHub para a VPS sozinho: o PR entra na `main` (merge automático quando a checagem fica verde) e, em até 5 minutos, o `ragnarok-vps/auto-deploy.ps1` atualiza a pasta do site (só com fast-forward, e volta atrás se o site quebrar). Por isso todo trabalho termina num **PR**, com merge feito pelo Claude depois da checagem verde. Ninguém edita o site direto na VPS: uma pasta "suja" trava o auto-deploy.

Fale com o dono em português e explique cada passo em linguagem simples.

## 1. Onde trabalhar

- Use um **clone do Git** (`git clone https://github.com/edgthiago/siteRagv3.git`). Uma pasta baixada como zip (sem `.git`) pode estar desatualizada: confira com `git status` antes de editar.
- Crie a branch a partir da `main` atualizada:
  ```
  git switch main && git pull
  git switch -c site/<assunto-curto>
  ```
  Prefixos usados no repo: `site/` (páginas, CSS, conteúdo), `tools/` (scripts e skills), `vps/AAAA-MM-DD` (mudanças vindas da VPS).
- Na VPS, **não** troque de branch em `C:\Users\Administrator\siteRagv3` (é a raiz do site e a pasta de NPCs do jogo).

## 2. Regras do conteúdo (antes de editar)

- **Visual:** mantenha o estilo atual (escuro, azul-marinho e laranja, fontes locais). Blocos novos copiam as classes que já existem em `css/v2.css` (`card`, `section-head`, `page-head page-head-art`, `cmd-table`, `note`...).
- **Honestidade:** o site só promete o que o servidor tem hoje. Antes de marcar algo como ligado ou "concluído", confira em `server/npc/ativos.txt` (linha começando com `#` = desligado) e no `CLAUDE.md` (o que não existe: doações em dinheiro, evento PvP, Discord). Se um NPC está ligado mas ninguém confirmou que o map-server o carregou, não divulgue: avise o dono.
- **Menu:** é repetido em todas as páginas `.html`. Página nova entra em **todas**, com `aria-current="page"` só na própria.
- **Roadmap:** edite só `data/roadmap.json` (a home e `roadmap.html` leem dele).
- **Lista de comandos:** existe no site (`wiki-comandos.html`) e no painel (`ragnarok-vps/fluxcp-wiki/themes/default/wiki/comandos.php`). Mude as duas juntas.
- **Assets:** mudou algo em `css/`, `js/`, `assets/` ou `manifest.json`? Incremente `CACHE_NAME` no `sw.js` (`ragnaverse-v29` → `v30`), senão quem instalou o site continua vendo a versão velha.
- **Nunca** vão para o Git: senhas, `conf/import`, `config/` do FluxCP, `.env`, dumps `.sql`, zips de backup.

## 3. Conferir antes do PR

Rode na raiz do repo (use o Python que existir: `python`, `python3` ou `py`):

```
python .claude/skills/publicar-site/scripts/checar.py
```

O script compara a branch com `origin/main` e roda o `tools/verificar-site.py` (o mesmo do GitHub Actions). Ele imprime:
- `ERRO`: corrija antes de abrir o PR (branch `main`, `CACHE_NAME` esquecido, página nova sem menu, possível senha no diff, arquivo proibido, verificar-site falhando);
- `AVISO`: não bloqueia, mas vai no texto do PR para o dono (NPC mudou, FluxCP mudou, branch atrasada, página fora do sitemap);
- `OK`: o que passou.

Depois **olhe no navegador**: sirva a pasta (`python -m http.server 8765`) e abra as páginas mudadas no computador (~1440px) e no celular (375px). O checador não vê se ficou bonito ou se algo quebrou no celular.

## 4. Commit, push e PR

- Se o Git reclamar de autor, configure só no clone com o e-mail "noreply" do GitHub do dono (`gh api user` dá o id e o login: `<id>+<login>@users.noreply.github.com`).
- Mensagem de commit em português, explicando o que mudou e por quê. No PowerShell, grave a mensagem num arquivo e use `git commit -F arquivo.txt` (o `-F -` com here-string falha).
- Abra o PR para a `main` com `gh pr create --base main --body-file ...`. Modelo do texto:

  ```
  ## O que muda
  - <mudança 1, em linguagem simples>

  ## Conferido
  - checar.py / verificar-site.py: OK
  - Olhado no navegador: <páginas, computador e celular>

  ## Depois do merge (VPS)
  - <só se houver AVISO: @reloadscript, rodar install-flux-*.ps1 na VPS, etc.>
  ```

- **Merge automático** (decisão do dono, 13/12/2026): espere a checagem "verificar" do PR ficar verde e faça o merge:
  ```bash
  gh api "repos/edgthiago/siteRagv3/commits/$(git rev-parse HEAD)/check-runs" --jq '.check_runs[]|select(.name=="verificar")|"\(.status) \(.conclusion)"'
  gh api -X PUT repos/edgthiago/siteRagv3/pulls/<n>/merge -f merge_method=merge
  ```
  Se a checagem falhar, corrija e envie de novo; nunca contorne. **Exceções** (só abrir o PR e perguntar ao dono): ligar NPC ainda não testado, mudar rates/regras/preços, apagar páginas ou dados, PR aberto por outra pessoa.
- Se houver outro PR aberto mexendo nos mesmos arquivos, diga se conflita (`git merge-tree --write-tree origin/<outra-branch> HEAD`).

## 5. O que dizer ao dono no fim

Link do PR, o que mudou em 2 a 4 linhas, o que foi conferido e, se houver, o que ele precisa fazer na VPS depois do merge (NPC → `@reloadscript` ou restart do map-server, que derruba jogadores; FluxCP → instalador `.ps1`). Nunca reinicie serviços do jogo sem o dono pedir.
