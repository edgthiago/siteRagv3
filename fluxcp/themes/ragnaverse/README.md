# Tema RagnaVerse para FluxCP

Instalação:
1. Copie `fluxcp/themes/ragnaverse/` para `<FluxCP>/themes/ragnaverse/`.
2. Em `<FluxCP>/config/application.php`: `'ThemeName' => array('ragnaverse', 'default')`
   (o `default` fica como fallback para as telas que o tema não sobrescreve; o primeiro da lista é o tema ativo).
3. Edite `pages/downloads.php` com os links do client e `donation.php` (ou variáveis de ambiente) com os links de doação.

O tema usa `css/clean.css` (home e layout) e `css/flux-compat.css` para estilizar as páginas nativas (login, cadastro, ranking, doações, conta...).
Imagens em `img/`: `hero.jpg`, `emblema.png`, `classes.jpg`, `evento-woe.jpg`. Taxas e links de download em `server.php`; doações em `donation.php`.

Telas próprias do tema: início, login, cadastro, minha conta, personagem, guild, loja de itens (`purchase/`), ranking de personagens, notícias e doações (`account/`, `character/`, `guild/`, `ranking/`, `news/`, `donate/`).
Para ter as mensagens do FluxCP em português, use `'DefaultLanguage' => 'pt_br'` no `config/application.php`.
As demais telas (ex.: minha conta) usam o tema `default` com o visual do `flux-compat.css`.

Menus: o cabeçalho tem os menus suspensos **Mais** (itens do menu do FluxCP, como bancos de itens e monstros) e **Admin** (só aparece para contas com permissão).
Admin com tela própria: cadastrar/editar item da loja e bloqueio de IP. As demais telas administrativas usam o tema `default` com o visual do `flux-compat.css`.

`server.php` controla o conteúdo da home: tipo, taxas, nível máximo, episódio, frase principal (`slogan`), os 4 diferenciais, o evento em destaque, os links de Wiki, Votar e Discord (somem se vazios) e os links de download.
A home também mostra o **Top 5 de jogadores** (lido do banco; contas de staff ficam de fora).
