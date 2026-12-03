<?php if (!defined('FLUX_ROOT')) exit; $bgAba = ''; $fmt = function ($n) { return number_format((float) $n, 0, ',', '.'); }; ?>
<?php if (!$ok): ?>
<h2>Battleground</h2>
<p class="wiki-lead">Estas estatísticas não estão disponíveis agora. Tente de novo em alguns minutos.</p>
<?php elseif (!$p): ?>
<h2>Battleground</h2>
<?php include __DIR__ . '/abas.inc' ?>
<p class="wiki-lead">Personagem não encontrado (ou ainda sem partidas de Battleground).</p>
<?php elseif ($p->showstats): ?>
<h2>Battleground: <?php echo htmlspecialchars($p->name) ?></h2>
<?php include __DIR__ . '/abas.inc' ?>
<p class="wiki-lead">Este jogador escolheu não mostrar as estatísticas de Battleground.</p>
<?php else: ?>
<h2>Battleground: <?php echo htmlspecialchars($p->name) ?></h2>
<?php include __DIR__ . '/abas.inc' ?>
<p><?php echo htmlspecialchars($this->jobClassText($p->class)) ?>, nível <?php echo (int) $p->base_level ?>
	<?php if ($p->guild_name): ?> &middot; guilda <?php echo htmlspecialchars($p->guild_name) ?><?php endif ?></p>

<h3>Geral</h3>
<table class="horizontal-table">
	<tr><th>Pontos</th><th>Vitórias</th><th>Derrotas</th><th>Empates</th><th>Abates</th><th>Mortes</th><th>Abandonos</th></tr>
	<tr>
		<td><strong><?php echo $fmt($p->points) ?></strong></td><td><?php echo $fmt($p->win) ?></td><td><?php echo $fmt($p->lost) ?></td>
		<td><?php echo $fmt($p->tie) ?></td><td><?php echo $fmt($p->kill_count) ?></td><td><?php echo $fmt($p->death_count) ?></td>
		<td><?php echo $fmt($p->deserter) ?></td>
	</tr>
</table>
<table class="horizontal-table">
	<tr><th>Dano causado</th><th>Maior dano</th><th>Dano recebido</th><th>Cura no time</th><th>Skills de suporte</th><th>Poções de HP</th><th>Poções de SP</th></tr>
	<tr>
		<td><?php echo $fmt($p->damage_done) ?></td><td><?php echo $fmt($p->top_damage) ?></td><td><?php echo $fmt($p->damage_received) ?></td>
		<td><?php echo $fmt($p->healing_done) ?></td><td><?php echo $fmt($p->support_skills_used) ?></td>
		<td><?php echo $fmt($p->hp_heal_potions) ?></td><td><?php echo $fmt($p->sp_heal_potions) ?></td>
	</tr>
</table>

<h3>Por modo</h3>
<?php $algum = false; foreach ($bgAtivos as $k): $m = $bgModos[$k];
	$jogos = $p->{$m['win']} + $p->{$m['lost']} + ($m['tie'] ? $p->{$m['tie']} : 0);
	if (!$jogos) continue; $algum = true; ?>
<h4><a href="<?php echo $this->url('battleground', 'modo', array('modo' => $k)) ?>"><?php echo htmlspecialchars($m['nome']) ?></a></h4>
<table class="horizontal-table">
	<tr><th>Vitórias</th><th>Derrotas</th><?php if ($m['tie']): ?><th>Empates</th><?php endif ?>
		<?php foreach ($m['extra'] as $rot): ?><th><?php echo htmlspecialchars($rot) ?></th><?php endforeach ?></tr>
	<tr><td><?php echo $fmt($p->{$m['win']}) ?></td><td><?php echo $fmt($p->{$m['lost']}) ?></td>
		<?php if ($m['tie']): ?><td><?php echo $fmt($p->{$m['tie']}) ?></td><?php endif ?>
		<?php foreach (array_keys($m['extra']) as $col): ?><td><?php echo $fmt($p->$col) ?></td><?php endforeach ?></tr>
</table>
<?php endforeach ?>
<?php if (!$algum): ?><p>Nenhuma partida nos modos divulgados.</p><?php endif ?>
<?php endif ?>
