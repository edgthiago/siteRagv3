<?php if (!defined('FLUX_ROOT')) exit; $bgAba = $chave; ?>
<h2>Battleground: <?php echo htmlspecialchars($modo['nome']) ?></h2>
<?php include __DIR__ . '/abas.inc' ?>
<?php if (!$ok): ?>
<p class="wiki-lead">O ranking não está disponível agora. Tente de novo em alguns minutos.</p>
<?php elseif (!$linhas): ?>
<p class="wiki-lead">Ninguém jogou <?php echo htmlspecialchars($modo['nome']) ?> ainda.</p>
<?php else: ?>
<p>Ordenar por:
	<?php if ($ordem === 'vitorias'): ?><strong>Vitórias</strong><?php else: ?><a href="<?php echo $this->url('battleground', 'modo', array('modo' => $chave, 'ordem' => 'vitorias')) ?>">Vitórias</a><?php endif ?>
	<?php foreach ($modo['extra'] as $col => $rot): ?>
		&middot;
		<?php if ($ordem === $col): ?><strong><?php echo htmlspecialchars($rot) ?></strong>
		<?php else: ?><a href="<?php echo $this->url('battleground', 'modo', array('modo' => $chave, 'ordem' => $col)) ?>"><?php echo htmlspecialchars($rot) ?></a><?php endif ?>
	<?php endforeach ?>
</p>
<table class="horizontal-table">
	<tr>
		<th>#</th><th>Personagem</th><th>Classe</th><th>Guilda</th>
		<th>Vitórias</th><th>Derrotas</th><?php if ($modo['tie']): ?><th>Empates</th><?php endif ?>
		<?php foreach ($modo['extra'] as $rot): ?><th><?php echo htmlspecialchars($rot) ?></th><?php endforeach ?>
	</tr>
	<?php foreach ($linhas as $i => $r): ?>
	<tr>
		<td><?php echo $i + 1 ?></td>
		<td><a href="<?php echo $this->url('battleground', 'jogador', array('id' => $r->char_id)) ?>"><?php echo htmlspecialchars($r->name) ?></a></td>
		<td><?php echo htmlspecialchars($this->jobClassText($r->class)) ?></td>
		<td><?php if ($r->guild_name): ?><?php if ($r->emblem_len): ?><img src="<?php echo $this->emblem($r->guild_id) ?>" alt="" /> <?php endif ?><?php echo htmlspecialchars($r->guild_name) ?><?php else: ?>-<?php endif ?></td>
		<td><?php echo number_format($r->v, 0, ',', '.') ?></td>
		<td><?php echo number_format($r->d, 0, ',', '.') ?></td>
		<?php if ($modo['tie']): ?><td><?php echo number_format($r->e, 0, ',', '.') ?></td><?php endif ?>
		<?php foreach (array_keys($modo['extra']) as $col): ?><td><?php echo number_format($r->$col, 0, ',', '.') ?></td><?php endforeach ?>
	</tr>
	<?php endforeach ?>
</table>
<?php endif ?>
