<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<h2>Mapas</h2>
<?php if ($mapData === null): ?>
<p>A lista de mapas não está disponível agora. Tente de novo em alguns minutos.</p>
<?php else: ?>
<p>Mapas do servidor (Pré-Renovação) e os monstros que nascem em cada um. Os nomes são os identificadores do jogo (por exemplo, <code>prt_fild08</code>), os mesmos usados em <code>@warp</code> e <code>@whereis</code>.</p>
<form class="search-form" method="get">
	<?php echo $this->moduleActionFormInputs($params->get('module')) ?>
	<p>
		<label for="name">Nome do mapa:</label>
		<input type="text" name="name" id="name" value="<?php echo htmlspecialchars($busca) ?>" />
		<label><input type="checkbox" name="todos" value="1"<?php if (!$soMobs) echo ' checked="checked"' ?> /> incluir mapas sem monstros</label>
		<input type="submit" value="Pesquisar" />
	</p>
</form>
<?php if ($maps): ?>
<p><?php echo number_format($total, 0, ',', '.') ?> mapa(s) encontrado(s). Página <?php echo $page ?> de <?php echo $pages ?>.</p>
<table class="horizontal-table">
	<tr><th>Mapa</th><th>ID do mapa</th><th>Tipo</th><th>Espécies de monstros</th><th>Monstros no mapa</th></tr>
	<?php foreach ($maps as $m): ?>
	<tr>
		<td><a href="<?php echo $this->url('map', 'view', array('map' => $m['name'])) ?>"><?php echo htmlspecialchars($m['name']) ?></a></td>
		<td align="right"><?php echo (int) $m['id'] ?></td>
		<td><?php echo htmlspecialchars($m['kind']) ?></td>
		<td align="right"><?php echo (int) $m['species'] ?></td>
		<td align="right"><?php echo number_format($m['amount'], 0, ',', '.') ?></td>
	</tr>
	<?php endforeach ?>
</table>
<p>
	<?php if ($page > 1): ?><a href="<?php echo $this->url('map', 'index', array('name' => $busca, 'todos' => $soMobs ? '' : '1', 'p' => $page - 1)) ?>">&laquo; Anterior</a><?php endif ?>
	<?php if ($page > 1 && $page < $pages): ?> · <?php endif ?>
	<?php if ($page < $pages): ?><a href="<?php echo $this->url('map', 'index', array('name' => $busca, 'todos' => $soMobs ? '' : '1', 'p' => $page + 1)) ?>">Próxima &raquo;</a><?php endif ?>
</p>
<?php else: ?>
<p>Nenhum mapa encontrado com esse nome.</p>
<?php endif ?>
<?php endif ?>
