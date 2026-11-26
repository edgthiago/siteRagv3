<?php if (!defined("FLUX_ROOT")) exit; /* HEADER.PHP - Template para FluxCP */ ?>
<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo htmlspecialchars($title ?? 'RagnaVerse'); ?></title>
    <link rel="stylesheet" href="<?php echo $this->themePath; ?>/css/style.css">
    <link href="https://fonts.googleapis.com/css2?family=MedievalSharp&display=swap" rel="stylesheet">
    <?php if (isset($this->extraHeadContent)) echo $this->extraHeadContent; ?>
</head>
<body>
    <header class="navbar">
        <div class="container nav-flex">
            <img src="<?php echo $this->themePath; ?>/img/logo.png" alt="RagnaVerse Logo" class="logo nav-logo">
            <nav>
                <ul>
                    <li><a href="<?php echo $this->url('main'); ?>" class="<?php echo $module == 'main' ? 'active' : ''; ?>">Início</a></li>
                    <li><a href="<?php echo $this->url('register'); ?>">Cadastro</a></li>
                    <li><a href="<?php echo $this->url('login'); ?>">Login</a></li>
                    <li><a href="<?php echo $this->url('ranking'); ?>">Ranking</a></li>
                    <li><a href="<?php echo $this->url('download'); ?>">Download</a></li>
                    <li><a href="<?php echo $this->url('news'); ?>">Notícias</a></li>
                    <li><a href="<?php echo $this->url('support'); ?>">Suporte</a></li>
                </ul>
            </nav>
        </div>
    </header>
    <main>
