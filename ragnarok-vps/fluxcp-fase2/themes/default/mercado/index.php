<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<h2>Mercado</h2>
<p>O que os jogadores estão vendendo agora nas lojas abertas (vendedores). Ache o que precisa e vá até a loja para comprar.</p>
<nav class="mk-tabs" aria-label="Mercado">
	<a href="<?php echo $this->url('mercado') ?>"<?php if ($ver === 'itens'): ?> aria-current="page"<?php endif ?>>Buscar item</a>
	<a href="<?php echo $this->url('mercado', 'index', array('ver' => 'lojas')) ?>"<?php if ($ver === 'lojas'): ?> aria-current="page"<?php endif ?>>Mural de lojas</a>
	<a href="<?php echo $this->url('buyingstore') ?>">Compradores (procura-se)</a>
	<a href="<?php echo $this->url('vending') ?>">Lista de lojas</a>
</nav>
<?php if ($ver === 'lojas'): ?>
<div class="wiki">
<?php if (!$lojas): ?>
<p class="wiki-lead">Nenhuma loja aberta no momento. Quando um jogador abrir uma loja (habilidade Comércio do Mercador), ela aparece aqui.</p>
<?php else: ?>
<p class="wiki-lead"><?php echo count($lojas) ?> <?php echo count($lojas) === 1 ? 'loja aberta' : 'lojas abertas' ?> agora no jogo.</p>
<div class="cols">
	<?php foreach ($lojas as $x): $l = $x['loja'] ?>
	<div class="card mk-loja">
		<h3><a href="<?php echo $this->url('vending', 'viewshop', array('id' => $l->id)) ?>"><?php echo htmlspecialchars($l->title) ?></a></h3>
		<p><?php echo htmlspecialchars($l->char_name ?: '-') ?> ·
			<?php if ((int) $l->autotrade): ?><span class="mk-st mk-off">loja aberta, vendedor ausente</span><?php else: ?><span class="mk-st mk-on">vendendo agora</span><?php endif ?></p>
		<?php if ($x['itens']): ?>
		<ul class="mk-itens">
			<?php foreach ($x['itens'] as $it): ?>
			<li><?php if ($it->refine > 0): ?>+<?php echo (int) $it->refine ?> <?php endif ?><?php echo htmlspecialchars($it->item_name ?: ('Item ' . $it->nameid)) ?> <span><?php echo number_format($it->price, 0, ',', '.') ?></span></li>
			<?php endforeach ?>
		</ul>
		<?php endif ?>
		<p class="mk-rod"><?php echo (int) $l->n ?> <?php echo (int) $l->n === 1 ? 'item' : 'itens' ?><?php if ($l->pmin !== null): ?> · desde <?php echo number_format($l->pmin, 0, ',', '.') ?><?php endif ?><br>
			<?php echo htmlspecialchars($l->map) ?> (<?php echo (int) $l->x ?>, <?php echo (int) $l->y ?>)</p>
		<a class="btn" href="<?php echo $this->url('vending', 'viewshop', array('id' => $l->id)) ?>">Ver a loja</a>
	</div>
	<?php endforeach ?>
</div>
<p class="note">Preços como o vendedor cadastrou. Lojas com o vendedor ausente continuam vendendo normalmente.</p>
<?php endif ?>
</div>
<?php else: ?>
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
<?php endif ?>
