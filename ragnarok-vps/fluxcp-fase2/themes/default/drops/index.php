<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<h2>Drops raros</h2>
<p>As últimas cartas, equipamentos e outros itens raros (chance de até 1%) que jogadores conseguiram no servidor. Só aparecem o personagem, o item, o monstro e a data.</p>
<?php if (!$ok): ?>
<p class="wiki-lead">Esta lista não está disponível agora. Tente de novo em alguns minutos.</p>
<?php elseif (!$drops): ?>
<p class="wiki-lead">Ainda não há drops raros registrados. Assim que alguém conseguir uma carta ou um item raro (chance de até 1%), ele aparece aqui.</p>
<?php else: ?>
<table class="horizontal-table">
	<tr><th>Data</th><th>Personagem</th><th>Item</th><th>Monstro</th><th>Tipo</th></tr>
	<?php foreach ($drops as $d): ?>
	<tr>
		<td><?php echo htmlspecialchars(date('d/m/Y H:i', strtotime($d->dt))) ?></td>
		<td><?php echo htmlspecialchars($d->char_name) ?></td>
		<td class="drop-item-cel"><?php
			// icone como no jogo: toda carta usa o mesmo; os demais vem da API do site (guardados na VPS)
			$ico = $d->kind === 'Carta' ? '/assets/jogo/carta.png' : '/api/?endpoint=icone&id=' . (int) $d->item_id;
		?><img class="item-ico" src="<?php echo htmlspecialchars($ico) ?>" width="24" height="24" alt="" loading="lazy" onerror="this.remove()" /> <?php echo htmlspecialchars($d->item_name) ?></td>
		<td><?php echo htmlspecialchars($d->mob_name ?: '-') ?></td>
		<td><?php echo htmlspecialchars($d->kind) ?></td>
	</tr>
	<?php endforeach ?>
</table>
<?php endif ?>
