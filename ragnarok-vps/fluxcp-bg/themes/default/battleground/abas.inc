<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<?php
// Banner da aba: arte em /assets/battleground/ (publicada pelo site). O modo Rush (chave "ru") usa o arquivo "rush".
$bgArte = array('geral' => 'battleground', 'ru' => 'rush');
$bgArq = isset($bgArte[$bgAba]) ? $bgArte[$bgAba] : $bgAba;
$bgNome = $bgAba === 'geral' ? 'da Battleground' : 'do modo ' . (isset($bgModos[$bgAba]) ? $bgModos[$bgAba]['nome'] : '');
if (preg_match('/^[a-z]+$/', $bgArq)): ?>
<figure class="bg-banner"><img src="/assets/battleground/<?php echo $bgArq ?>.webp" srcset="/assets/battleground/<?php echo $bgArq ?>-640.webp 640w, /assets/battleground/<?php echo $bgArq ?>.webp 960w" sizes="(max-width: 1000px) 100vw, 960px" width="960" height="400" alt="Arte <?php echo htmlspecialchars($bgNome) ?>" onerror="this.parentNode.style.display='none'" /></figure>
<?php endif ?>
<p class="bg-abas">
	<?php if ($bgAba === 'geral'): ?><strong>Geral</strong><?php else: ?><a href="<?php echo $this->url('battleground') ?>">Geral</a><?php endif ?>
	<?php foreach ($bgAtivos as $k): ?>
		&middot;
		<?php if ($bgAba === $k): ?><strong><?php echo htmlspecialchars($bgModos[$k]['nome']) ?></strong>
		<?php else: ?><a href="<?php echo $this->url('battleground', 'modo', array('modo' => $k)) ?>"><?php echo htmlspecialchars($bgModos[$k]['nome']) ?></a><?php endif ?>
	<?php endforeach ?>
</p>
