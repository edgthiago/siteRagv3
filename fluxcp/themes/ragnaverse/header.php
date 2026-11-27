<?php if (!defined('FLUX_ROOT')) exit; ?>
<?php $rv = include dirname(__FILE__) . '/server.php'; ?>
<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <?php if (isset($metaRefresh)): ?>
    <meta http-equiv="refresh" content="<?php echo (int)$metaRefresh['seconds'] ?>; URL=<?php echo htmlspecialchars($metaRefresh['location']) ?>">
    <?php endif ?>
    <title><?php echo htmlspecialchars(Flux::config('SiteTitle')); if (isset($title)) echo ': ' . htmlspecialchars($title); ?></title>
    <meta name="description" content="<?php echo htmlspecialchars('RagnaVerse: ' . $rv['tipo'] . ', ' . $rv['rate_base'] . ' de EXP. ' . $rv['slogan']); ?>">
    <meta property="og:title" content="<?php echo htmlspecialchars(Flux::config('SiteTitle')); ?>">
    <meta property="og:description" content="<?php echo htmlspecialchars($rv['slogan']); ?>">
    <meta property="og:type" content="website">
    <meta name="theme-color" content="#0d0b17">
    <link rel="icon" href="<?php echo $this->themePath('img/emblema.png') ?>" type="image/png">
    <link rel="stylesheet" href="<?php echo $this->themePath('css/clean.css') ?>">
    <link rel="stylesheet" href="<?php echo $this->themePath('css/flux-compat.css') ?>">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=MedievalSharp&display=swap" rel="stylesheet">
    <script src="<?php echo $this->themePath('js/jquery-1.8.3.min.js') ?>"></script>
    <script src="<?php echo $this->themePath('js/flux.datefields.js') ?>"></script>
    <script>
        $(document).ready(function () {
            $('.money-input').keyup(function () {
                var v = parseInt($(this).val() / <?php echo (float)Flux::config('CreditExchangeRate') ?: 1 ?>, 10);
                $('.credit-input').val(isNaN(v) ? '?' : v);
            }).keyup();
            $('.credit-input').keyup(function () {
                var v = parseFloat($(this).val() * <?php echo (float)Flux::config('CreditExchangeRate') ?: 1 ?>);
                $('.money-input').val(isNaN(v) ? '?' : v.toFixed(2));
            }).keyup();
            if (typeof processDateFields === 'function') processDateFields();
        });
        function refreshSecurityCode(sel) {
            var clean = <?php echo Flux::config('UseCleanUrls') ? 'true' : 'false' ?>;
            $(sel).attr('src', "<?php echo $this->url('captcha') ?>" + (clean ? '?nocache=' : '&nocache=') + Math.random());
        }
        function toggleSearchForm() { $('.search-form').slideToggle('fast'); }
    </script>
    <?php if (Flux::config('EnableReCaptcha')): ?><script src="https://www.google.com/recaptcha/api.js"></script><?php endif ?>
    <?php if (isset($this->extraHeadContent)) echo $this->extraHeadContent; ?>
</head>
<body>
    <a class="skip-link" href="#conteudo">Ir para o conteúdo</a>
    <?php $adminMenuItems = $this->getAdminMenuItems(); $menuItems = $this->getMenuItems(); ?>
    <header class="navbar">
        <div class="container nav-flex">
            <a href="<?php echo $this->basePath ?>" class="brand"><img src="<?php echo $this->themePath('img/emblema.png') ?>" alt="" class="emblema"><span class="brand-name">RagnaVerse</span></a>
            <button type="button" class="nav-toggle" aria-label="Menu" onclick="document.getElementById('nav').classList.toggle('open')">Menu</button>
            <ul class="nav-links" id="nav">
                <li><a href="<?php echo $this->url('main') ?>" class="<?php echo $params->get('module') == 'main' ? 'active' : '' ?>">Início</a></li>
                <li><a href="<?php echo $this->url('news') ?>">Notícias</a></li>
                <li><a href="<?php echo $this->url('ranking', 'character') ?>">Ranking</a></li>
                <li><a href="<?php echo $this->url('pages', 'content', array('path' => 'downloads')) ?>">Download</a></li>
                <li><a href="<?php echo $this->url('donate') ?>">Doações</a></li>
                <?php if ($rv['link_wiki']): ?><li><a href="<?php echo htmlspecialchars($rv['link_wiki']) ?>" target="_blank" rel="noopener noreferrer">Wiki</a></li><?php endif ?>
                <?php if ($rv['link_votar']): ?><li><a href="<?php echo htmlspecialchars($rv['link_votar']) ?>" target="_blank" rel="noopener noreferrer">Votar</a></li><?php endif ?>
                <?php if (!empty($menuItems)): ?>
                <li class="dropdown"><details><summary>Mais</summary><div class="dropdown-panel">
                    <?php foreach ($menuItems as $menuCategory => $menus): if (empty($menus)) continue; ?>
                    <p class="dropdown-title"><?php echo htmlspecialchars(Flux::message($menuCategory)) ?></p>
                    <?php foreach ($menus as $menuItem): ?>
                    <a href="<?php echo $menuItem['url'] ?>"><?php echo htmlspecialchars(Flux::message($menuItem['name'])) ?></a>
                    <?php endforeach ?>
                    <?php endforeach ?>
                </div></details></li>
                <?php endif ?>
                <?php if (!empty($adminMenuItems)): ?>
                <li class="dropdown"><details><summary>Admin</summary><div class="dropdown-panel">
                    <?php foreach ($adminMenuItems as $menuItem): ?>
                    <a href="<?php echo $this->url($menuItem['module'], $menuItem['action']) ?>"><?php echo htmlspecialchars(Flux::message($menuItem['name'])) ?></a>
                    <?php endforeach ?>
                </div></details></li>
                <?php endif ?>
                <?php if ($session->isLoggedIn()): ?>
                <li><a href="<?php echo $this->url('account', 'view') ?>">Minha conta</a></li>
                <li><a href="<?php echo $this->url('account', 'logout') ?>">Sair</a></li>
                <?php else: ?>
                <li><a href="<?php echo $this->url('account', 'login') ?>">Entrar</a></li>
                <li><a href="<?php echo $this->url('account', 'create') ?>" class="btn btn-gold">Criar conta</a></li>
                <?php endif ?>
            </ul>
        </div>
    </header>
    <main id="conteudo" class="flux-content<?php echo $params->get('module') == 'main' ? ' is-home' : '' ?>">
        <?php if ($message = $session->getMessage()): ?>
            <p class="message"><?php echo htmlspecialchars($message) ?></p>
        <?php endif ?>
        <?php include $this->themePath('main/submenu.php', true) ?>
        <?php include $this->themePath('main/pagemenu.php', true) ?>
        <?php if (in_array($params->get('module'), array('donate', 'purchase'))) include $this->themePath('main/balance.php', true) ?>
