<?php if (!defined("FLUX_ROOT")) exit; /* themes/ragnaverse/main/index.php */ ?>

<?php
$info = include dirname(__DIR__) . '/server.php';
$stats = array('online' => '—', 'accounts' => '—', 'chars' => '—');
try {
    if (isset($server)) {
        foreach (array(
            'online'   => "SELECT COUNT(*) AS total FROM {$server->charMapDatabase}.`char` WHERE online = 1",
            'accounts' => "SELECT COUNT(*) AS total FROM {$server->loginDatabase}.login WHERE sex != 'S'",
            'chars'    => "SELECT COUNT(*) AS total FROM {$server->charMapDatabase}.`char`",
        ) as $k => $sql) {
            $sth = $server->connection->getStatement($sql);
            $sth->execute();
            $row = $sth->fetch();
            $stats[$k] = number_format((int)$row->total, 0, ',', '.');
        }
    }
} catch (Exception $e) { /* mantém '—' se o banco não responder */ }
?>
<section class="hero-modern">
    <div class="hero-overlay"></div>
    <div class="hero-content">
        <h1>O Novo RagnaVerse</h1>
        <p>Experimente o futuro dos servidores privados: moderno, seguro, inovador.<br>Eventos diários, suporte 24h e uma comunidade apaixonada.</p>
        <a href="<?php echo $this->url('account', 'create'); ?>" class="btn hero-btn">Jogue Agora</a>
    </div>
</section>

<section class="server-band">
    <p class="server-tagline"><?php echo htmlspecialchars($info['tipo']); ?>, do jeito certo: equilíbrio, eventos e uma comunidade ativa.</p>
    <ul class="rates-strip">
        <li><strong><?php echo htmlspecialchars($info['rate_base']); ?></strong><span>EXP base</span></li>
        <li><strong><?php echo htmlspecialchars($info['rate_job']); ?></strong><span>EXP classe</span></li>
        <li><strong><?php echo htmlspecialchars($info['rate_drop']); ?></strong><span>Drop</span></li>
        <li><strong><?php echo htmlspecialchars($info['nivel_max']); ?></strong><span>Nível máx.</span></li>
        <li><strong><?php echo htmlspecialchars($info['episodio']); ?></strong><span>Episódio</span></li>
    </ul>
    <ul class="status-bar">
        <li><strong><?php echo $stats['online']; ?></strong><span>Jogadores online</span></li>
        <li><strong><?php echo $stats['accounts']; ?></strong><span>Contas</span></li>
        <li><strong><?php echo $stats['chars']; ?></strong><span>Personagens</span></li>
    </ul>
</section>

<section class="steps-modern" id="comece">
    <h2>Comece a jogar</h2>
    <ol class="steps-grid">
        <li class="glass"><span class="step-n">1</span><h3>Crie sua conta</h3><p>Cadastro gratuito, leva menos de um minuto.</p><a class="btn btn-outline" href="<?php echo $this->url('account', 'create'); ?>">Criar conta</a></li>
        <li class="glass"><span class="step-n">2</span><h3>Baixe o client</h3><p>Instale o client completo do RagnaVerse.</p><a class="btn btn-outline" href="#download">Ver downloads</a></li>
        <li class="glass"><span class="step-n">3</span><h3>Entre e jogue</h3><p>Faça login no jogo e comece sua aventura.</p><a class="btn btn-outline" href="<?php echo $this->url('account', 'login'); ?>">Fazer login</a></li>
    </ol>
</section>

<section class="download-modern glass" id="download">
    <h2>Download</h2>
    <p>Client completo para Windows.</p>
    <div class="download-actions">
        <?php foreach (array('download_main' => 'Baixar client', 'download_mir1' => 'Mirror 1', 'download_mir2' => 'Mirror 2') as $k => $label): ?>
            <?php if ($info[$k]): ?>
                <a class="btn <?php echo $k === 'download_main' ? 'hero-btn' : 'btn-outline'; ?>" href="<?php echo htmlspecialchars($info[$k]); ?>" target="_blank" rel="noopener noreferrer"><?php echo $label; ?></a>
            <?php else: ?>
                <span class="btn btn-outline" aria-disabled="true"><?php echo $label; ?> (em breve)</span>
            <?php endif; ?>
        <?php endforeach; ?>
    </div>
</section>

<section class="news-modern">
    <h2>Últimas Notícias</h2>
    <div class="news-list-modern">
        <?php if (!empty($news) && (int)Flux::config('CMSNewsType') === 1): foreach ($news as $nrow): ?>
        <article class="news-card glass">
            <h3><?php echo htmlspecialchars($nrow->title); ?></h3>
            <div><?php echo $nrow->body; ?></div>
            <span class="news-date"><?php echo date('d/m/Y', strtotime($nrow->created)); ?></span>
        </article>
        <?php endforeach; else: ?>
        <p>Nenhuma notícia publicada ainda.</p>
        <?php endif; ?>
    </div>
</section>

<section class="classes-modern">
    <h2>Classes</h2>
    <p>Seis caminhos para começar: Espadachim, Mago, Arqueiro, Noviço, Gatuno e Mercador.</p>
    <img src="<?php echo $this->themePath('img/classes.jpg') ?>" alt="Classes iniciais: Espadachim, Mago, Arqueiro, Noviço, Gatuno e Mercador" loading="lazy">
</section>

<section class="events-modern">
    <h2>Eventos</h2>
    <div class="events-grid">
        <article class="event-card glass">
            <img src="<?php echo $this->themePath('img/evento-woe.jpg') ?>" alt="Guerra do Emperium" loading="lazy">
            <div class="event-body">
                <h3>Guerra do Emperium (WoE)</h3>
                <p>Guildas disputam os castelos todo sábado às 20h. Prepare sua guild e conquiste o domínio.</p>
            </div>
        </article>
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

