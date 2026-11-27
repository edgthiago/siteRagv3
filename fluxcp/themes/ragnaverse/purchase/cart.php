<?php if (!defined('FLUX_ROOT')) exit; ?>
<h2>Carrinho</h2>
<div class="cart-bar">
	<span><strong class="cart-item-count"><?php echo number_format(count($items)) ?></strong> item(ns) &middot; subtotal <strong class="cost"><?php echo number_format($total=$server->cart->getTotal()) ?></strong> crédito(s)</span>
	<a class="btn btn-gold" href="<?php echo $this->url('purchase', 'checkout') ?>">Ir para o pagamento</a>
</div>
<form action="<?php echo $this->url('purchase', 'remove') ?>" method="post">
	<ul class="cart-list">
		<?php foreach ($items as $num => $item): ?>
		<li class="cart-line">
			<div class="shop-item-image">
			<?php if (($item->shop_item_use_existing && ($image=$this->itemImage($item->shop_item_nameid))) || ($image=$this->shopItemImage($item->shop_item_id))): ?>
				<img src="<?php echo $image ?>?nocache=<?php echo rand() ?>" alt="" />
			<?php endif ?>
			</div>
			<div class="cart-line-body">
				<h4>
					<label>
						<input type="checkbox" name="num[]" value="<?php echo $num ?>" />
						<?php echo htmlspecialchars($item->shop_item_name) ?>
					</label>
				</h4>
				<?php if ($item->shop_item_qty > 1): ?>
				<p class="shop-item-qty">Quantidade: <span class="qty"><?php echo number_format($item->shop_item_qty) ?></span></p>
				<?php endif ?>
				<p class="shop-item-cost"><span class="cost"><?php echo number_format($item->shop_item_cost) ?></span> créditos</p>
				<p class="shop-item-action">
					<?php if ($auth->actionAllowed('item', 'view')): ?>
						<?php echo $this->linkToItem($item->shop_item_nameid, 'Ver item') ?>
					<?php endif ?>
					<a href="<?php echo $this->url('purchase', 'remove', array('num' => $num)) ?>">Remover</a>
					<a href="<?php echo $this->url('purchase', 'add', array('id' => $item->shop_item_id, 'cart' => true)) ?>">Adicionar outro</a>
				</p>
				<p class="shop-item-info"><?php echo nl2br(htmlspecialchars($item->shop_item_info)) ?></p>
			</div>
		</li>
		<?php endforeach ?>
	</ul>
	<p class="remove-from-cart">
		<input type="submit" value="Remover itens selecionados" />
	</p>
</form>
<form action="<?php echo $this->url('purchase', 'clear') ?>" method="post">
	<p class="remove-from-cart">
		<input type="submit" value="Esvaziar carrinho" class="btn-ghost" />
	</p>
</form>
