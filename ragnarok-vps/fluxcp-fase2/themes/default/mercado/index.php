<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<h2>Mercado</h2>
<p>Procure itens que jogadores estão vendendo agora nas lojas abertas (vendedores). Os preços são em zeny. <a href="<?php echo $this->url('vending') ?>">Ver todas as lojas abertas</a> · <a href="<?php echo $this->url('buyingstore') ?>">Ver compradores</a></p>
<form class="search-form" method="get">
	<?php echo $this->moduleActionFormInputs($params->get('module')) ?>
	<p>
		<label for="item">Nome ou ID do item:</label>
		<input type="text" name="item" id="item" value="<?php echo htmlspecialchars($busca) ?>" />
		<input type="submit" value="Pesquisar" />
		<?php if ($busca !== ''): ?><a href="<?php echo $this->url('mercado') ?>">Limpar</a><?php endif ?>
	</p>
</form>
<?php if ($rows): ?>
<?php echo $paginator->infoText() ?>
<table class="horizontal-table">
	<tr>
		<th><?php echo $paginator->sortableColumn('item_name', 'Item') ?></th>
		<th><?php echo $paginator->sortableColumn('amount', 'Quantidade') ?></th>
		<th><?php echo $paginator->sortableColumn('price', 'Preço (zeny)') ?></th>
		<th>Vendedor</th>
		<th>Loja</th>
		<th><?php echo $paginator->sortableColumn('map', 'Onde') ?></th>
	</tr>
	<?php foreach ($rows as $r): ?>
	<tr>
		<td>
			<?php if ($r->refine > 0): ?>+<?php echo (int) $r->refine ?> <?php endif ?>
			<a href="<?php echo $this->url('item', 'view', array('id' => $r->nameid)) ?>"><?php echo htmlspecialchars($r->item_name ?: ('Item ' . $r->nameid)) ?></a><?php if ($r->slots > 0): ?> [<?php echo (int) $r->slots ?>]<?php endif ?>
			<?php if ($r->card0 && !in_array((int) $r->card0, array(254, 255, -256), true)): ?><span class="not-applicable">(com cartas)</span><?php endif ?>
		</td>
		<td align="right"><?php echo number_format($r->amount, 0, ',', '.') ?></td>
		<td align="right"><?php echo number_format($r->price, 0, ',', '.') ?>z</td>
		<td><?php echo htmlspecialchars($r->char_name ?: '-') ?></td>
		<td><a href="<?php echo $this->url('vending', 'viewshop', array('id' => $r->vending_id)) ?>"><?php echo htmlspecialchars($r->title) ?></a></td>
		<td><?php echo htmlspecialchars($r->map) ?> (<?php echo (int) $r->x ?>, <?php echo (int) $r->y ?>)</td>
	</tr>
	<?php endforeach ?>
</table>
<?php echo $paginator->getHTML() ?>
<?php elseif ($totalAll === 0): ?>
<p class="wiki-lead">Nenhuma loja aberta no momento. Quando um jogador abrir uma loja (habilidade Vending do Mercador), os itens dele aparecem aqui. Volte mais tarde!</p>
<?php else: ?>
<p class="wiki-lead">Nenhum item encontrado com esse nome nas lojas abertas agora. Tente outra palavra ou <a href="<?php echo $this->url('mercado') ?>">veja tudo que está à venda</a>.</p>
<?php endif ?>
