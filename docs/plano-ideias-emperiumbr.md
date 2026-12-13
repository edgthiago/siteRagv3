# Plano: ideias tiradas do EmperiumBR (dez/2026)

Comparação feita em 13/12/2026 com o site emperiumbr.com (páginas Home, Informações, Wiki, Mercado,
Rankings e Regras). Aqui está **tudo o que vale fazer**, em ordem, dividido entre **site** (feito pelo
Claude do GitHub, por PR) e **jogo** (feito na VPS pelo Claude da VPS ou pelo sócio).

**Regra de sempre (CLAUDE.md, regra 5):** nada de "jogo" aparece no site antes de estar ligado e
testado. Cada item do jogo, depois de testado, ganha um item correspondente no site (wiki/informações).

Legenda: **[S]** site (PR) · **[J]** jogo (VPS) · **R** pede reiniciar o map-server (avisar antes, derruba
os jogadores) · **@r** basta `@reloadscript`.

---

## 0. Antes de tudo: rates definitivas

As rates de hoje (EXP 1000x, drop 10000x, MVP 1000x) **são de teste**. As definitivas serão rates baixas,
compatíveis com um 99/70 clássico (valor a decidir pelo dono).

- [ ] **[J] R** Dono decide as rates. Claude da VPS muda `C:\rathena\conf\import\battle_conf.txt` (backup antes).
- [x] **[S]** Tirar os números fixos de teste do site. Os blocos com `js-rate-*` já são lidos da configuração ao vivo,
      mas há texto fixo em:
      - `index.html`: `meta description`, `og:description`, JSON-LD e o valor inicial dos `kpi` (linhas ~10, 19, 70, 132-133);
      - `servidor.html`: valores iniciais e textos "Vários níveis por monstro" / "Nos MVPs o drop é 1.000x" (~60-62);
      - `noticias.html`: notícia "Bem-vindo ao RagnaVerse" (~71). Trocar por notícia de mudança de rates.
      Texto de apoio deve sair da API (ex.: "Nos MVPs é Nx" lido da configuração), sem número escrito à mão.
- [ ] **[S]** Atualizar a regra 5 do `CLAUDE.md` com as rates novas.
- [ ] Rever o que dependia da rate alta: preços da Loja de Eventos, prêmios das Missões de Caça, check-in, kit
      inicial (seção 2). Em rate baixa, consumível vale muito mais.

## 1. Site (PRs aqui no GitHub)

### 1.1 Página de Informações completa (`servidor.html`)
- [x] **[S]** Bloco "Mecânicas", lido da configuração real pela API (`/api/?endpoint=status` ou endpoint novo `info`):
      status máximo, ASPD máxima, DEX para conjuração instantânea, perda de EXP ao morrer, bônus de EXP por
      atacante extra, diferença máxima de nível para dividir EXP no grupo, lealdade de pet e de homúnculo,
      EXP de MVP e de quests. (Arquivos: `conf/battle/*.conf` + `conf/import/battle_conf.txt`; o PHP já lê as rates
      desse jeito.)
- [ ] **[S]** Bloco "Sistemas": um cartão por sistema, com uma linha explicando. Só entra o que estiver marcado
      como testado na seção 2 (lista mantida em `js/site-config.js` ou num JSON, fonte única).
- [ ] **[S]** Tabela "Guerra do Emperium" (dias, horários, castelos), lida da agenda real. Se não houver agenda fixa,
      dizer isso.

### 1.2 Rankings novos (FluxCP `ragnarok-vps/fluxcp-rankings` e/ou API do site)
Todos sem contas da equipe (grupo GM), como os rankings de hoje.
- [x] **[S]** **Classes mais jogadas**: contagem de personagens por classe (`char.class`), em gráfico de barras.
- [x] **[S]** **Mais ricos**: zeny do personagem (+ banco de zeny da conta, quando o banco for ligado).
- [x] **[S]** **MVP do mês** (já existia em `ranking-mvp.html`; a nova página `rankings.html` aponta para ela): o mesmo ranking de MVP filtrado pelo mês atual (`mvplog.mvp_date`), com o mês anterior
      guardado como "campeão de novembro" etc.
- [x] **[S]** **Top Nível** com filtro por classe.
- [x] **[S]** / [ ] **[J] @r** **Corrida ao 99** (site e script prontos; falta ligar `corrida99.txt` no `ativos.txt`): o banco não guarda quando o personagem chegou ao 99. Script
      `server/npc/corrida99.txt` com `OnPCBaseLvUpEvent` grava em tabela própria (`ragnaverse_corrida99`:
      char_id, classe, data) quando `BaseLevel == 99` (e outra linha para classe 70). Site mostra os primeiros
      por classe. Começa a contar quando for ligado (avisar isso na página).

### 1.3 Mercado com abas (`ragnarok-vps/fluxcp-fase2/modules/mercado`)
- [x] **[S]** **Mural de lojas**: cartões por loja (título, vendedor, mapa e coordenadas, nº de itens, menor preço) e
      selo "vendendo agora" / "vendedor ausente" (`autotrade` na tabela `vendings`).
- [x] **[S]** **Busca por item** (já existia no Mercado): digita o item e vê todas as lojas que vendem, do mais barato ao mais caro.
- [ ] **[S]** **Procura-se**: lojas de compra (`buyingstores` + `buyingstore_items`). Só mostrar a aba depois que as lojas de
      compra forem testadas no jogo (2.2).
- [ ] **[S+J]** **Índice de preços**: preço médio/mínimo por item nos últimos 30 dias. Precisa de histórico: tarefa
      agendada na VPS (a cada hora) copia as lojas para uma tabela `ragnaverse_precos` (data, item, preço, qtd).

### 1.4 Wiki
- [x] **[S]** **Busca na wiki** (já existia) (campo no topo que filtra títulos e textos das páginas).
- [x] **[S]** **Primeiros passos numerado**: do cadastro até o primeiro mapa de upar (já existe a seção; deixar em
      passos 1, 2, 3... e linkar o `@guia` quando ele existir).
- [ ] **[S]** Página "Sistemas do servidor" na wiki, uma seção por sistema testado (mesma fonte do 1.1).
- [x] **[S]** "Onde upar": no painel, Mapas > Onde upar (`?module=map&nivel=N`), calculado com os monstros que nascem em cada mapa.

### 1.5 Regras
- [ ] **Dono** decide os 3 pontos em aberto de `docs/regras-rascunho.md` (multi-conta, devolução em golpes, recurso
      de punição) e confirma a regra do `@afk`.
- [ ] **[S]** Publicar `regras.html` (no menu de **todas** as páginas, sitemap, `CACHE_NAME`), no formato
      seções numeradas 1.1, 1.2... com índice no topo. Sem canal de denúncia enquanto não houver suporte público.

### 1.6 Home
- [x] **[S]** Bloco "Recompensas" só com o que existe (check-in, eventos, missões de caça), cada um com link para a wiki.
- [x] **[S]** "Campeão de MVP do mês": o campeão da home já é o 1º do ranking do mês.

## 2. Jogo (VPS, Claude da VPS; backup antes de cada mudança)

### 2.1 Diagnóstico (fazer primeiro)
- [x] **[J]** Script `ragnarok-vps/diagnostico-sistemas.ps1` (pronto; falta rodar na VPS) (só lê, não muda nada): lista em
      `conf/battle/feature.conf` + imports o estado de `bank`, `buying_store`, `search_stores`, `refineui`,
      `equipswitch`, `pet_evolution`/`pet_autofeed`, `stylist`, `mvp_tomb`, `attendance`, `achievement`,
      e em `drops.conf` o `rare_drop_announce`. Mostra também o PACKETVER compilado (alguns sistemas exigem cliente
      novo; o nosso é 2022-04-06, deve servir para todos). **Este script pode ser escrito aqui e rodado lá.**

### 2.2 Sistemas nativos do rAthena (ligar, se estiverem desligados, e testar no cliente)
Para cada um: ligar → testar com conta comum → marcar como testado → entrar no site (1.1/1.4).
- [ ] **[J] R** **Túmulo de MVP** (`mvp_tomb`): mostra quem matou e a hora.
- [ ] **[J] R** **Banco de zeny** (`feature.bank`): compartilhado entre personagens da conta.
- [ ] **[J] R** **Lojas de compra** (`buying_store`) e **busca de lojas** (`search_stores`, Catálogo Universal).
- [ ] **[J] R** **Janela de refino** (`refineui`): confirmar que respeita as chances da pré-renovação.
- [ ] **[J] R** **Troca de equipamento** (`equipswitch`).
- [ ] **[J] R** **Evolução de pet e alimentação automática** (`pet_evolution`, `pet_autofeed`).
- [ ] **[J] R** **Estilista** (`stylist`): cabelo, cor e roupa.
- [ ] **[J]** **Link de item no chat**: é do cliente; só testar e documentar.
- [ ] **[J] R** **Anúncio de drop raro** (`rare_drop_announce` em `drops.conf`, valor em 0,01%; ex.: 333 = 3,33%).
      **Só depois das rates baixas**: com drop 10000x quase nada seria "raro". Combina com a página Drops raros.
- [ ] **[J] R** Comandos de conforto para jogador comum (`groups.yml`, grupo 0), já listados na pesquisa de
      concorrentes (P1.1): `@autoloot`, `@alootid`, `@noks`, `@showexp`, `@whodrops`, `@mi`, `@time`. Atualizar
      `wiki-comandos.html` junto.

> Juntar tudo que pede **R** num único reinício do map-server, com aviso aos jogadores.

### 2.3 Scripts novos (podem ser escritos aqui em `server/npc`, ligados lá com `@reloadscript`)
- [ ] **[S+J] @r** **`@guia`**: comando que mostra onde upar para o nível do personagem, até o 99, em faixas
      (mapas pré-renovação). Textos sem acento (o cliente mostra acento como símbolo). Mesmos dados da wiki (1.4).
- [ ] **[S+J] @r** **Kit de boas-vindas**: entregue uma vez por conta no primeiro login (variável `#KIT_INICIAL`),
      só consumíveis de nível baixo. Calibrar para as rates novas.
- [ ] **[S+J] @r** **Corrida ao 99** (ver 1.2).

### 2.4 Depois
- [ ] **[J]** Agenda fixa da Guerra do Emperium (`agit_controller`), depois publicar no site (1.1).
- [ ] **[J]** Tarefa agendada do índice de preços (1.3).
- [ ] **[J]** Gerar novo zip em `C:\backups` depois do bloco 2.2.

## 3. O que NÃO fazer (mesmo que o EmperiumBR tenha)
- Aba "Pix" e venda de personagem por dinheiro real (RMT): risco jurídico e contradiz o "sem P2W".
- Recompensa de booster do Discord e votação em top-lists: não temos Discord; votação fica para a Fase 4.
- Rate escolhida por personagem (1x/3x/5x): decisão de design grande; não entra nesta lista.
- Loja em destaque paga com cash no mercado: só se o dono quiser; hoje não há público para isso.

## 4. Ordem sugerida
1. Seção 0 (rates) + 2.1 (diagnóstico): definem o que é verdade.
2. Site que não depende do jogo: 1.2 (classes, ricos, MVP do mês, filtro), 1.3 (mural e busca), 1.4 (busca e passos).
3. Bloco 2.2 inteiro num só reinício + scripts 2.3.
4. Site com o que foi testado: 1.1 (Sistemas), 1.3 (Procura-se), 1.6, wiki de sistemas.
5. Regras (1.5) quando o dono decidir.
