<?php if (!defined('FLUX_ROOT')) exit; ?>
<h2>Resgates pendentes</h2>
<?php if ($items): ?>
<p>Você tem <?php echo number_format($total) ?> item(ns) aguardando resgate.</p>
<div class="table-wrap"><table class="vertical-table">
	<tr>
		<th>Item</th>
		<th>Qtd.</th>
		<th>Custo</th>
		<th>Saldo (antes)</th>
		<th>Saldo (depois)</th>
		<th>Data da compra</th>
	</tr>
	<?php foreach ($items as $item): ?>
	<tr>
		<td>
			<?php if ($item->item_name): ?>
				<?php if ($auth->actionAllowed('item', 'view')): ?>
					<?php echo $this->linkToItem($item->nameid, $item->item_name) ?>
				<?php else: ?>
					<?php echo htmlspecialchars($item->nameid) ?>
				<?php endif ?>
			<?php else: ?>
				<span class="not-applicable">Desconhecido</span>
			<?php endif ?>
		</td>
		<td><?php echo number_format($item->quantity) ?></td>
		<td><?php echo number_format($item->cost) ?></td>
		<td><?php echo number_format($item->credits_before) ?></td>
		<td><?php echo number_format($item->credits_after) ?></td>
		<td><?php echo $this->formatDateTime($item->purchase_date) ?></td>
	</tr>
	<?php endforeach ?>
</table></div>
<?php else: ?>
<p>Nenhum item aguardando resgate. Para comprar, vá até a <a href="<?php echo $this->url('purchase') ?>">loja</a>.</p>
<?php endif ?>
