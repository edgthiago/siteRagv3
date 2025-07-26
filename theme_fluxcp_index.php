<?php /* INDEX.PHP - Home dinâmica para FluxCP */ ?>
<?php include 'theme_fluxcp_header.php'; ?>

<!-- Banner rotativo, hero, diferenciais, etc. -->
<!-- Exemplo de uso de variáveis dinâmicas do FluxCP -->
<section class="hero-modern">
    <div class="hero-overlay"></div>
    <div class="hero-content">
        <h1>O Novo RagnaVerse</h1>
        <p>Experimente o futuro dos servidores privados: moderno, seguro, inovador.<br>Eventos diários, suporte 24h e uma comunidade apaixonada.</p>
        <a href="<?php echo $this->url('register'); ?>" class="btn hero-btn">Jogue Agora</a>
    </div>
</section>

<section class="news-modern">
    <h2>Últimas Notícias</h2>
    <div class="news-list-modern">
        <?php foreach($newsList as $news): ?>
        <article class="news-card glass">
            <h3><?php echo htmlspecialchars($news['title']); ?></h3>
            <p><?php echo htmlspecialchars($news['summary']); ?></p>
            <span class="news-date"><?php echo date('d/m/Y', strtotime($news['date'])); ?></span>
        </article>
        <?php endforeach; ?>
    </div>
</section>


<!-- Seção de Doações -->
<section class="doacoes-section glass">
    <h2>Doações</h2>
    <p>Ajude o RagnaVerse a crescer e receba benefícios exclusivos no jogo!</p>
    <div class="doacoes-opcoes">
        <a href="#" class="btn hero-btn">Doar via PIX</a>
        <a href="#" class="btn btn-outline">Doar via PagSeguro</a>
        <a href="#" class="btn btn-outline">Doar via PayPal</a>
    </div>
    <div class="doacoes-info">
        <h3>Como funciona?</h3>
        <ul>
            <li>Escolha a forma de doação acima.</li>
            <li>Após doar, envie o comprovante para nosso Discord ou e-mail.</li>
            <li>Receba seus pontos ou benefícios em até 24h!</li>
        </ul>
        <p class="doacoes-suporte">Dúvidas? Fale com a staff no <a href="#" class="discord-link">Discord</a>.</p>
    </div>
</section>

<?php include 'theme_fluxcp_footer.php'; ?>
