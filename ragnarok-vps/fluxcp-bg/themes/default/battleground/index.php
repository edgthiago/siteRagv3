<?php if (!defined('FLUX_ROOT')) exit; $bgAba = 'geral'; ?>
<h2>Battleground</h2>
<?php include __DIR__ . '/abas.inc' ?>
<p>Ranking de todos os modos somados. Entre na fila dentro do jogo com <code>@joinbg</code> ou pelo recrutador
da Battleground nas cidades. Os pontos vêm das vitórias e das ações em cada partida.</p>
<?php if (!$ok): ?>
<p class="wiki-lead">O ranking não está disponível agora. Tente de novo em alguns minutos.</p>
<?php elseif (!$linhas): ?>
<p class="wiki-lead">Ainda não há partidas registradas. Assim que alguém jogar uma Battleground, o ranking aparece aqui.</p>
<?php else: ?>
<p>Ordenar por:
	<?php $prim = true; foreach ($ordens as $k => $o): ?>
		<?php if (!$prim) echo '&middot;'; $prim = false ?>
		<?php if ($k === $ordem): ?><strong><?php echo $o[0] ?></strong>
		<?php else: ?><a href="<?php echo $this->url('battleground', 'index', array('ordem' => $k)) ?>"><?php echo $o[0] ?></a><?php endif ?>
	<?php endforeach ?>
</p>
<table class="horizontal-table">
	<tr>
		<th>#</th><th>Personagem</th><th>Classe</th><th>Guilda</th><th>Pontos</th>
		<th>Vitórias</th><th>Derrotas</th><th>Empates</th><th>Abates</th><th>Mortes</th><th>Dano</th>
	</tr>
	<?php foreach ($linhas as $i => $r): ?>
	<tr>
		<td><?php echo $i + 1 ?></td>
		<td><a href="<?php echo $this->url('battleground', 'jogador', array('id' => $r->char_id)) ?>"><?php echo htmlspecialchars($r->name) ?></a></td>
		<td><?php echo htmlspecialchars($this->jobClassText($r->class)) ?></td>
		<td><?php if ($r->guild_name): ?><?php if ($r->emblem_len): ?><img src="<?php echo $this->emblem($r->guild_id) ?>" alt="" /> <?php endif ?><?php echo htmlspecialchars($r->guild_name) ?><?php else: ?>-<?php endif ?></td>
		<td><strong><?php echo number_format($r->points, 0, ',', '.') ?></strong></td>
		<td><?php echo number_format($r->win, 0, ',', '.') ?></td>
		<td><?php echo number_format($r->lost, 0, ',', '.') ?></td>
		<td><?php echo number_format($r->tie, 0, ',', '.') ?></td>
		<td><?php echo number_format($r->kill_count, 0, ',', '.') ?></td>
		<td><?php echo number_format($r->death_count, 0, ',', '.') ?></td>
		<td><?php echo number_format($r->damage_done, 0, ',', '.') ?></td>
	</tr>
	<?php endforeach ?>
</table>
<?php endif ?>
