<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<?php if ($map): ?>
<h2>Mapa <?php echo htmlspecialchars($mapName) ?></h2>
<p>ID do mapa: <strong><?php echo (int) $map['id'] ?></strong> · Tipo: <?php echo htmlspecialchars(ragnaMapKind($mapName)) ?> · <a href="<?php echo $this->url('map') ?>">Voltar à lista de mapas</a></p>
<?php if ($mobs): ?>
<table class="horizontal-table">
	<tr><th>ID</th><th>Monstro</th><th>Nível</th><th>HP</th><th>EXP de base</th><th>EXP de classe</th><th>Quantidade no mapa</th></tr>
	<?php foreach ($mobs as $mob): ?>
	<tr>
		<td align="right"><?php echo $mob['id'] ?></td>
		<td><?php if ($mob['mvp']): ?><span class="mvp">MVP!</span> <?php endif ?><a href="<?php echo $this->url('monster', 'view', array('id' => $mob['id'])) ?>"><?php echo htmlspecialchars($mob['name']) ?></a></td>
		<td align="right"><?php echo number_format($mob['level'], 0, ',', '.') ?></td>
		<td align="right"><?php echo number_format($mob['hp'], 0, ',', '.') ?></td>
		<td align="right"><?php echo number_format($mob['base_exp'], 0, ',', '.') ?></td>
		<td align="right"><?php echo number_format($mob['job_exp'], 0, ',', '.') ?></td>
		<td align="right"><?php echo number_format($mob['amount'], 0, ',', '.') ?></td>
	</tr>
	<?php endforeach ?>
</table>
<?php else: ?>
<p>Não há monstros programados para nascer neste mapa (cidades e interiores costumam ser assim).</p>
<?php endif ?>
<?php else: ?>
<h2>Mapa não encontrado</h2>
<p>Esse mapa não existe. <a href="<?php echo $this->url('map') ?>">Ver a lista de mapas</a>.</p>
<?php endif ?>
