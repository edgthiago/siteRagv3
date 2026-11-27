<?php if (!defined('FLUX_ROOT')) exit; ?>
<h2>Pagamento</h2>
<p>Depois de confirmar, você resgata os itens no jogo pelo <span class="keyword">NPC de resgate</span>.</p>

<div class="kv-card"><div class="kv-grid">
	<div class="kv"><div class="kv-label">Subtotal</div><div class="kv-value"><span class="cart-sub-total"><?php echo number_format($total=$server->cart->getTotal()) ?></span> crédito(s)</div></div>
	<div class="kv"><div class="kv-label">Saldo após a compra</div><div class="kv-value"><span class="remaining-balance"><?php echo number_format($session->account->balance - $total) ?></span> crédito(s)</div></div>
	<div class="kv"><div class="kv-label">Servidor</div><div class="kv-value"><?php echo htmlspecialchars($server->serverName) ?></div></div>
</div></div>
<p class="important">Atenção: estes itens só podem ser resgatados no servidor <span class="server-name"><?php echo htmlspecialchars($server->serverName) ?></span>.</p>
<form action="<?php echo $this->url ?>" method="post">
	<?php echo $this->moduleActionFormInputs($params->get('module'), 'checkout') ?>
	<input type="hidden" name="process" value="1" />
	<button type="submit" onclick="return confirm('Confirmar a compra dos itens abaixo?')">
		<strong>Confirmar compra</strong>
	</button>
</form>

<h3>Itens no carrinho</h3>
<p><span class="cart-item-count"><?php echo number_format(count($items)) ?></span> item(ns).</p>
<ul class="cart-list">
	<?php foreach ($items as $item): ?>
	<li class="cart-line">
		<div class="cart-line-body">
			<h4>
				<?php if ($auth->actionAllowed('item', 'view')): ?>
					<?php echo $this->linkToItem($item->shop_item_nameid, $item->shop_item_name) ?>
				<?php else: ?>
					<?php echo htmlspecialchars($item->shop_item_nameid) ?>
				<?php endif ?>
			</h4>
			<?php if ($item->shop_item_qty > 1): ?>
			<p class="shop-item-qty">Quantidade: <span class="qty"><?php echo number_format($item->shop_item_qty) ?></span></p>
			<?php endif ?>
			<p class="shop-item-cost"><span class="cost"><?php echo number_format($item->shop_item_cost) ?></span> créditos</p>
			<p class="shop-item-info"><?php echo nl2br(htmlspecialchars($item->shop_item_info)) ?></p>
		</div>
	</li>
	<?php endforeach ?>
</ul>
