<?php if (!defined('FLUX_ROOT')) exit; ?>
<h2>Loja de itens</h2>
<p class="shop-intro">Os itens da loja são comprados com <span class="keyword">créditos de doação</span>, não com dinheiro. Os créditos são dados a quem <a href="<?php echo $this->url('donate') ?>">doa para o servidor</a>.</p>

<nav class="pills">
	<a href="<?php echo $this->url('purchase', 'index') ?>"<?php if (is_null($category)) echo ' class="current-shop-category"' ?>>
		<?php echo htmlspecialchars(Flux::message('AllLabel')) ?> (<?php echo number_format($total) ?>)
	</a>
<?php foreach ($categories as $catID => $catName): ?>
	<a href="<?php echo $this->url('purchase', 'index', array('category' => $catID)) ?>"<?php if (!is_null($category) && $category === (string)$catID) echo ' class="current-shop-category"' ?>>
		<?php echo htmlspecialchars($catName) ?> (<?php echo number_format($categoryCount[$catID]) ?>)
	</a>
<?php endforeach ?>
</nav>

<?php if ($categoryName): ?>
<h3>Categoria: <?php echo htmlspecialchars($categoryName) ?></h3>
<?php endif ?>

<?php if ($items): ?>
<?php if ($session->isLoggedIn()): ?>
	<?php if ($cartItems=$server->cart->getCartItemNames()): ?>
	<div class="cart-bar">
		<span>Carrinho: <strong><?php echo number_format(count($cartItems)) ?></strong> item(ns) &middot; subtotal <strong class="cost"><?php echo number_format($server->cart->getTotal()) ?></strong> crédito(s)</span>
		<a class="btn btn-gold" href="<?php echo $this->url('purchase', 'cart') ?>">Ver carrinho</a>
	</div>
	<?php endif ?>
<?php endif ?>
<p class="paginator-info"><?php echo $paginator->infoText() ?></p>
<div class="shop-grid">
	<?php foreach ($items as $item): ?>
	<article class="shop-card">
		<div class="shop-item-image">
		<?php if (($item->shop_item_use_existing && ($image=$this->itemImage($item->shop_item_nameid))) || ($image=$this->shopItemImage($item->shop_item_id))): ?>
			<img src="<?php echo $image ?>?nocache=<?php echo rand() ?>" alt="" />
		<?php endif ?>
		</div>
		<div class="shop-card-body">
			<h4 class="shop-item-name">
				<?php if ($item->shop_item_qty > 1): ?>
				<span class="qty"><?php echo number_format($item->shop_item_qty) ?>x</span>
				<?php endif ?>
				<?php echo $this->linkToItem($item->shop_item_nameid, $item->shop_item_name) ?>
			</h4>
			<p class="shop-item-info"><?php echo $item->shop_item_info ?></p>
			<p class="shop-item-action">
				<?php if ($auth->actionAllowed('item', 'view')): ?>
				<?php echo $this->linkToItem($item->shop_item_nameid, 'Ver item') ?>
				<?php endif ?>
				<?php if ($auth->allowedToEditShopItem): ?>
				<a href="<?php echo $this->url('itemshop', 'edit', array('id' => $item->shop_item_id)) ?>">Editar</a>
				<?php endif ?>
				<?php if ($auth->allowedToDeleteShopItem): ?>
				<a href="<?php echo $this->url('itemshop', 'delete', array('id' => $item->shop_item_id)) ?>"
					onclick="return confirm('Tem certeza que deseja remover este item da loja?')">Excluir</a>
				<?php endif ?>
			</p>
		</div>
		<div class="shop-card-foot">
			<span class="price"><span class="cost"><?php echo number_format($item->shop_item_cost) ?></span> créditos</span>
			<?php if ($auth->actionAllowed('purchase', 'add')): ?>
			<a class="btn btn-gold" href="<?php echo $this->url('purchase', 'add', array('id' => $item->shop_item_id)) ?>">Adicionar</a>
			<?php endif ?>
		</div>
	</article>
	<?php endforeach ?>
</div>
<?php echo $paginator->getHTML() ?>
<?php else: ?>
<p>Não há itens à venda no momento.</p>
<?php endif ?>
