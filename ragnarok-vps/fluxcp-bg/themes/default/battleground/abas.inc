<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<p class="bg-abas">
	<?php if ($bgAba === 'geral'): ?><strong>Geral</strong><?php else: ?><a href="<?php echo $this->url('battleground') ?>">Geral</a><?php endif ?>
	<?php foreach ($bgAtivos as $k): ?>
		&middot;
		<?php if ($bgAba === $k): ?><strong><?php echo htmlspecialchars($bgModos[$k]['nome']) ?></strong>
		<?php else: ?><a href="<?php echo $this->url('battleground', 'modo', array('modo' => $k)) ?>"><?php echo htmlspecialchars($bgModos[$k]['nome']) ?></a><?php endif ?>
	<?php endforeach ?>
</p>
