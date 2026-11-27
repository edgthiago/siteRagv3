<?php
if (!defined('FLUX_ROOT')) exit;
?>
<div class="auth-page admin-form"><h2>Loja de itens</h2>
<h3>Editar item da loja</h3>
<?php if ($item): ?>
<?php if (!empty($errorMessage)): ?>
<p class="red"><?php echo htmlspecialchars($errorMessage) ?></p>
<?php endif ?>
<form action="<?php echo $this->urlWithQs ?>" method="post" enctype="multipart/form-data">
<?php if (!$stackable): ?>
<input type="hidden" name="qty" value="1" />
<?php endif ?>
<div class="form-card">
	<div class="field">
		<div class="label">ID na loja</div>
		<div class="control"><?php echo htmlspecialchars($item->shop_item_id) ?></div>
	</div>
	<div class="field">
		<div class="label">ID do item</div>
		<div class="control"><?php echo $this->linkToItem($item->shop_item_nameid, $item->shop_item_nameid) ?></div>
	</div>
	<div class="field">
		<div class="label">Nome</div>
		<div class="control"><?php echo htmlspecialchars($item->shop_item_name) ?></div>
	</div>
	<div class="field">
		<div class="label"><label for="category">Categoria</label></div>
		<div class="control">
			<select name="category" id="category">
				<option value="none"<?php if (is_null($category) || strtolower($category) == 'none') echo ' selected="selected"' ?>><?php echo htmlspecialchars(Flux::message('NoneLabel')) ?></option>
				<?php foreach ($categories as $categoryID => $cat): ?>
					<option value="<?php echo (int)$categoryID ?>"<?php if ($category === (string)$categoryID) echo ' selected="selected"' ?>><?php echo htmlspecialchars($cat) ?></option>
				<?php endforeach ?>
			</select>
		</div>
	</div>
	<div class="field">
		<div class="label"><label for="cost">Créditos</label></div>
		<div class="control"><input type="text" class="short" name="cost" id="cost" value="<?php echo htmlspecialchars($cost) ?>" /></div>
	</div>
	<?php if ($stackable): ?>
	<div class="field">
		<div class="label"><label for="qty">Quantidade</label></div>
		<div class="control"><input type="text" class="short" name="qty" id="qty" value="<?php echo htmlspecialchars($quantity) ?>" /></div>
	</div>
	<?php endif ?>
	<div class="field">
		<div class="label"><label for="info">Descrição</label></div>
		<div class="control">
			<textarea name="info" id="info"><?php echo htmlspecialchars($info) ?></textarea>
		</div>
	</div>
	<div class="field">
		<div class="label"><label for="image">Imagem</label></div>
		<div class="control">
			<input type="file" name="image" id="image" />
			<label>Attempt to use existing item image? <input type="checkbox" name="use_existing" value="1"<?php if ($item->shop_item_use_existing) echo ' checked="checked"' ?> /></label>
			<?php if ($image=$this->shopItemImage($item->shop_item_id)): ?>
			<p>
				Current image:
				<?php if ($auth->actionAllowed('itemshop', 'imagedel')): ?>
					<a href="<?php echo $this->url('itemshop', 'imagedel', array('id' => $item->shop_item_id)) ?>">(Delete)</a>
				<?php endif ?>
			</p>
			<p><img src="<?php echo $image ?>" /></p>
			<?php endif ?>
		</div>
	</div>
	<div class="field">
		<div class="control">
			<input type="submit" value="Salvar" />
		</div>
	</div>
</div>
</form>
<?php else: ?>
<p>Não é possível editar um item desconhecido. <a href="javascript:history.go(-1)">Go back</a>.</p>
<?php endif ?>
</div>
