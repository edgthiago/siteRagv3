# Tema RagnaVerse para FluxCP

Instalação:
1. Copie `fluxcp/themes/ragnaverse/` para `<FluxCP>/themes/ragnaverse/`.
2. Em `<FluxCP>/config/application.php`: `'ThemeName' => array('ragnaverse', 'default')`
   (o `default` fica como fallback para as telas que o tema não sobrescreve; o primeiro da lista é o tema ativo).
3. Edite `pages/downloads.php` com os links do client e `donation.php` (ou variáveis de ambiente) com os links de doação.

O tema usa `css/clean.css` (home e layout) e `css/flux-compat.css` para estilizar as páginas nativas (login, cadastro, ranking, doações, conta...).
Imagens em `img/`: `hero.jpg`, `emblema.png`, `classes.jpg`, `evento-woe.jpg`. Taxas e links de download em `server.php`; doações em `donation.php`.
