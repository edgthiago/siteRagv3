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
$top = array();
try {
    if (isset($server)) {
        $hide = (int)Flux::config('RankingHideGroupLevel'); if ($hide < 1) { $hide = 1; }
        $sql = "SELECT c.name, c.class, c.base_level, c.job_level FROM {$server->charMapDatabase}.`char` c "
             . "LEFT JOIN {$server->loginDatabase}.login l ON l.account_id = c.account_id "
             . "WHERE l.group_id < $hide ORDER BY c.base_level DESC, c.base_exp DESC LIMIT 5";
        $sth = $server->connection->getStatement($sql);
        $sth->execute();
        $top = $sth->fetchAll();
    }
} catch (Exception $e) { $top = array(); }
?>
<?php $donation = include dirname(__DIR__) . '/donation.php'; ?>
<section class="hero">
    <div class="hero-inner">
        <p class="eyebrow"><?php echo htmlspecialchars($info['tipo']); ?> · Episódio <?php echo htmlspecialchars($info['episodio']); ?></p>
        <h1>RagnaVerse</h1>
        <p class="lead"><?php echo htmlspecialchars($info['slogan']); ?></p>
        <div class="hero-actions">
            <?php if ($session->isLoggedIn()): ?>
            <a class="btn btn-gold" href="<?php echo $this->url('account', 'view'); ?>">Minha conta</a>
            <a class="btn" href="<?php echo $this->url('purchase'); ?>">Loja de itens</a>
            <?php else: ?>
            <a class="btn btn-gold" href="<?php echo $this->url('account', 'create'); ?>">Criar conta grátis</a>
            <a class="btn" href="#download">Baixar o client</a>
            <?php endif; ?>
        </div>
    </div>
</section>

<section class="strip container">
    <ul>
        <li><strong><?php echo $stats['online']; ?></strong><span>Online</span></li>
        <li><strong><?php echo $stats['accounts']; ?></strong><span>Contas</span></li>
        <li><strong><?php echo htmlspecialchars($info['rate_base']); ?> / <?php echo htmlspecialchars($info['rate_job']); ?></strong><span>EXP base / classe</span></li>
        <li><strong><?php echo htmlspecialchars($info['rate_drop']); ?></strong><span>Drop</span></li>
        <li><strong><?php echo htmlspecialchars($info['nivel_max']); ?></strong><span>Nível máx.</span></li>
    </ul>
</section>


<section class="section container features">
    <h2>Por que jogar no RagnaVerse</h2>
    <div class="features-grid">
        <?php foreach ($info['diferenciais'] as $d): ?>
        <div><h3><?php echo htmlspecialchars($d[0]); ?></h3><p><?php echo htmlspecialchars($d[1]); ?></p></div>
        <?php endforeach; ?>
    </div>
</section>

<section class="section container" id="comece">
    <h2>Comece a jogar</h2>
    <p class="sub">Três passos e você já está em Prontera.</p>
    <ol class="steps">
        <li><h3>1. Crie sua conta</h3><p>Cadastro gratuito, leva menos de um minuto.</p><a href="<?php echo $this->url('account', 'create'); ?>">Criar conta →</a></li>
        <li><h3>2. Baixe o client</h3><p>Instale o client completo do RagnaVerse.</p><a href="#download">Ver downloads →</a></li>
        <li><h3>3. Entre e jogue</h3><p>Faça login no jogo e comece a aventura.</p><a href="<?php echo $this->url('account', 'login'); ?>">Fazer login →</a></li>
    </ol>
</section>

<section class="section container cols">
    <div>
        <h2>Últimas notícias</h2>
        <p class="sub">Novidades, manutenção e eventos.</p>
        <ul class="news-list">
            <?php if (!empty($news) && (int)Flux::config('CMSNewsType') === 1): foreach ($news as $nrow): ?>
            <li>
                <h3><?php echo htmlspecialchars($nrow->title); ?></h3>
                <time><?php echo date('d/m/Y', strtotime($nrow->created)); ?></time>
                <div><?php echo $nrow->body; ?></div>
            </li>
            <?php endforeach; else: ?>
            <li><div>Nenhuma notícia publicada ainda.</div></li>
            <?php endif; ?>
        </ul>
    </div>
    <aside>
    <div class="panel" id="download">
        <h3>Download</h3>
        <p>Client completo para Windows.</p>
        <div class="actions">
            <?php foreach (array('download_main' => 'Baixar client', 'download_mir1' => 'Mirror 1', 'download_mir2' => 'Mirror 2') as $k => $label): ?>
                <?php if ($info[$k]): ?>
                    <a class="btn <?php echo $k === 'download_main' ? 'btn-gold' : ''; ?>" href="<?php echo htmlspecialchars($info[$k]); ?>" target="_blank" rel="noopener noreferrer"><?php echo $label; ?></a>
                <?php else: ?>
                    <span class="btn" aria-disabled="true"><?php echo $label; ?> (em breve)</span>
                <?php endif; ?>
            <?php endforeach; ?>
        </div>
    </div>
    <div class="panel panel-top">
        <h3>Melhores jogadores</h3>
        <?php if ($top): ?>
        <ol class="top-list">
            <?php foreach ($top as $i => $row): ?>
            <li><span class="pos"><?php echo $i + 1; ?></span><span class="who"><strong><?php echo htmlspecialchars($row->name); ?></strong><small><?php echo htmlspecialchars($this->jobClassText($row->class)); ?></small></span><span class="lv"><?php echo (int)$row->base_level; ?>/<?php echo (int)$row->job_level; ?></span></li>
            <?php endforeach; ?>
        </ol>
        <a class="more" href="<?php echo $this->url('ranking', 'character'); ?>">Ver ranking completo →</a>
        <?php else: ?>
        <p>Nenhum jogador ainda. Seja o primeiro!</p>
        <?php endif; ?>
    </div>
    </aside>
</section>

<section class="section container classes">
    <h2>Classes</h2>
    <p class="sub">Espadachim, Mago, Arqueiro, Noviço, Gatuno e Mercador: escolha seu caminho.</p>
    <img src="<?php echo $this->themePath('img/classes.jpg') ?>" alt="Classes iniciais: Espadachim, Mago, Arqueiro, Noviço, Gatuno e Mercador" loading="lazy">
</section>

<section class="section container">
    <div class="event">
        <img src="<?php echo $this->themePath('img/evento-woe.jpg') ?>" alt="Guerra do Emperium" loading="lazy">
        <div>
            <p class="eyebrow">Evento semanal</p>
            <h3><?php echo htmlspecialchars($info['evento_nome']); ?></h3>
            <p><?php echo htmlspecialchars($info['evento_texto']); ?></p>
        </div>
    </div>
</section>

<section class="section container">
    <div class="donate">
        <div>
            <h2>Apoie o servidor</h2>
            <p>Doações mantêm o servidor no ar e financiam eventos. Após doar, envie o comprovante ao nosso <?php if ($donation['discord_url']): ?><a href="<?php echo htmlspecialchars($donation['discord_url']); ?>" target="_blank" rel="noopener noreferrer">Discord</a><?php else: ?>Discord<?php endif; ?> e receba seus benefícios em até 24h.</p>
        </div>
        <div class="actions">
            <button type="button" class="btn btn-gold" data-pix="<?php echo htmlspecialchars($donation['pix_key']); ?>" onclick="navigator.clipboard.writeText(this.dataset.pix).then(()=>{this.textContent='Chave PIX copiada!'})">Copiar chave PIX</button>
            <?php if ($donation['pagseguro_url']): ?><a href="<?php echo htmlspecialchars($donation['pagseguro_url']); ?>" class="btn" target="_blank" rel="noopener noreferrer">PagSeguro</a><?php else: ?><span class="btn" aria-disabled="true">PagSeguro (em breve)</span><?php endif; ?>
            <?php if ($donation['paypal_url']): ?><a href="<?php echo htmlspecialchars($donation['paypal_url']); ?>" class="btn" target="_blank" rel="noopener noreferrer">PayPal</a><?php else: ?><span class="btn" aria-disabled="true">PayPal (em breve)</span><?php endif; ?>
        </div>
    </div>
</section>
