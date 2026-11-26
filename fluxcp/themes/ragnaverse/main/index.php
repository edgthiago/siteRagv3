<?php if (!defined("FLUX_ROOT")) exit; /* themes/ragnaverse/main/index.php */ ?>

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
        <?php foreach(($newsList ?? []) as $news): ?>
        <article class="news-card glass">
            <h3><?php echo htmlspecialchars($news['title']); ?></h3>
            <p><?php echo htmlspecialchars($news['summary']); ?></p>
            <span class="news-date"><?php echo date('d/m/Y', strtotime($news['date'])); ?></span>
        </article>
        <?php endforeach; ?>
    </div>
</section>


<?php $donation = include dirname(__DIR__) . '/donation.php'; ?>
<!-- Seção de Doações -->
<section class="doacoes-section glass">
    <h2>Doações</h2>
    <p>Ajude o RagnaVerse a crescer e receba benefícios exclusivos no jogo!</p>
    <div class="doacoes-opcoes">
        <button type="button" class="btn hero-btn" data-pix="<?php echo htmlspecialchars($donation['pix_key']); ?>" onclick="navigator.clipboard.writeText(this.dataset.pix).then(()=>{this.textContent='Chave PIX copiada!'})">Doar via PIX</button>
        <?php if ($donation['pagseguro_url']): ?><a href="<?php echo htmlspecialchars($donation['pagseguro_url']); ?>" class="btn btn-outline" target="_blank" rel="noopener noreferrer">Doar via PagSeguro</a><?php else: ?><span class="btn btn-outline" aria-disabled="true" title="Em breve">Doar via PagSeguro (em breve)</span><?php endif; ?>
        <?php if ($donation['paypal_url']): ?><a href="<?php echo htmlspecialchars($donation['paypal_url']); ?>" class="btn btn-outline" target="_blank" rel="noopener noreferrer">Doar via PayPal</a><?php else: ?><span class="btn btn-outline" aria-disabled="true" title="Em breve">Doar via PayPal (em breve)</span><?php endif; ?>
    </div>
    <div class="doacoes-info">
        <h3>Como funciona?</h3>
        <ul>
            <li>Escolha a forma de doação acima.</li>
            <li>Após doar, envie o comprovante para nosso Discord ou e-mail.</li>
            <li>Receba seus pontos ou benefícios em até 24h!</li>
        </ul>
        <p class="doacoes-suporte">Dúvidas? Fale com a staff no <?php if ($donation['discord_url']): ?><a href="<?php echo htmlspecialchars($donation['discord_url']); ?>" class="discord-link" target="_blank" rel="noopener noreferrer">Discord</a><?php else: ?>Discord<?php endif; ?>.</p>
    </div>
</section>

