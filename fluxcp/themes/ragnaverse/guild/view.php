<?php if (!defined('FLUX_ROOT')) exit; ?>
<?php if ($guild): ?>
<?php $na = '<span class="not-applicable">Nenhum</span>'; ?>
<div class="profile-head">
	<?php if ($guild->emblem): ?><img class="profile-img emblem-lg" src="<?php echo $this->emblem($guild->guild_id) ?>" alt="" /><?php endif ?>
	<div>
		<p class="eyebrow">Guild · nível <?php echo number_format($guild->guild_lv) ?></p>
		<h2><?php echo htmlspecialchars($guild->name) ?></h2>
		<p class="profile-sub">
			Líder:
			<?php if ($auth->allowedToViewCharacter): ?><?php echo $this->linkToCharacter($guild->char_id, $guild->guild_master) ?><?php else: ?><?php echo htmlspecialchars($guild->guild_master) ?><?php endif ?>
			&middot; <?php echo number_format($guild->connect_member) ?> online de <?php echo number_format($guild->max_member) ?> vagas
		</p>
	</div>
</div>

<div class="kv-card"><div class="kv-grid">
	<div class="kv"><div class="kv-label">ID da guild</div><div class="kv-value"><?php echo htmlspecialchars($guild->guild_id) ?></div></div>
	<div class="kv"><div class="kv-label">ID do líder</div><div class="kv-value"><?php echo htmlspecialchars($guild->char_id) ?></div></div>
	<div class="kv"><div class="kv-label">ID do emblema</div><div class="kv-value"><?php echo number_format($guild->emblem) ?></div></div>
	<div class="kv"><div class="kv-label">Membros online</div><div class="kv-value"><?php echo number_format($guild->connect_member) ?></div></div>
	<div class="kv"><div class="kv-label">Capacidade</div><div class="kv-value"><?php echo number_format($guild->max_member) ?></div></div>
	<div class="kv"><div class="kv-label">Nível médio</div><div class="kv-value"><?php echo number_format($guild->average_lv) ?></div></div>
	<div class="kv"><div class="kv-label">EXP da guild</div><div class="kv-value"><?php echo number_format($guild->exp) ?></div></div>
	<div class="kv"><div class="kv-label">EXP para subir</div><div class="kv-value"><?php echo number_format($guild->next_exp) ?></div></div>
	<div class="kv"><div class="kv-label">Pontos de skill</div><div class="kv-value"><?php echo number_format($guild->skill_point) ?></div></div>
	<div class="kv kv-wide"><div class="kv-label">Aviso 1</div><div class="kv-value"><?php echo trim($guild->mes1) ? htmlspecialchars($guild->mes1) : $na ?></div></div>
	<div class="kv kv-wide"><div class="kv-label">Aviso 2</div><div class="kv-value"><?php echo trim($guild->mes2) ? htmlspecialchars($guild->mes2) : $na ?></div></div>
</div></div>
<h3>Alianças de “<?php echo htmlspecialchars($guild->name) ?>”</h3>
<?php if ($alliances): ?>
	<p><?php echo htmlspecialchars($guild->name) ?> has <?php echo count($alliances) ?> Alliance(s).</p>
	<div class="table-wrap"><table class="vertical-table">
		<tr>
			<th>ID</th>
			<th>Guild</th>
		</tr>
		<?php foreach ($alliances AS $alliance): ?>
		<tr>
			<td align="right">
				<?php if ($auth->allowedToViewGuild): ?>
					<?php echo $this->linkToGuild($alliance->alliance_id, $alliance->alliance_id) ?>
				<?php else: ?>
					<?php echo htmlspecialchars($alliance->alliance_id) ?>
				<?php endif ?>
			</td>
			<td><?php echo htmlspecialchars($alliance->name) ?></td>
		</tr>
		<?php endforeach ?>
	</table></div>
<?php else: ?>
	<p>Esta guild não tem alianças.</p>
<?php endif ?>
<h3>Oposições de “<?php echo htmlspecialchars($guild->name) ?>”</h3>
<?php if ($oppositions): ?>
	<p><?php echo htmlspecialchars($guild->name) ?> has <?php echo count($oppositions) ?> Opposition(s).</p>
	<div class="table-wrap"><table class="vertical-table">
		<tr>
			<th>ID</th>
			<th>Guild</th>
		</tr>
		<?php foreach ($oppositions AS $opposition): ?>
		<tr>
			<td align="right">
				<?php if ($auth->allowedToViewGuild): ?>
					<?php echo $this->linkToGuild($opposition->alliance_id, $opposition->alliance_id) ?>
				<?php else: ?>
					<?php echo htmlspecialchars($opposition->alliance_id) ?>
				<?php endif ?>
			</td>
			<td><?php echo htmlspecialchars($opposition->name) ?></td>
		</tr>
		<?php endforeach ?>
	</table></div>
<?php else: ?>
	<p>Esta guild não tem oposições.</p>
<?php endif ?>
<h3>Membros de “<?php echo htmlspecialchars($guild->name) ?>”</h3>
<?php if ($members): ?>
	<p><?php echo htmlspecialchars($guild->name) ?> has <?php echo count($members) ?> guild member(s).</p>
	<div class="table-wrap"><table class="vertical-table">
		<tr>
			<th>Nome</th>
			<th>Classe</th>
			<th>Nível base</th>
			<th>Nível classe</th>
			<th>EXP doada</th>
			<th>ID do cargo</th>
			<th>Cargo</th>
			<th>Permissões</th>
			<th>Taxa</th>
			<th>Último login</th>
		</tr>
		<?php foreach ($members AS $member): ?>
		<tr>
			<td align="right">
				<?php if ($auth->allowedToViewCharacter): ?>
					<?php echo $this->linkToCharacter($member->char_id, $member->name) ?>
				<?php else: ?>
					<?php echo htmlspecialchars($member->name) ?>
				<?php endif ?>
			</td>
			<td>
				<?php if ($job=$this->jobClassText($member->class)): ?>
					<?php echo htmlspecialchars($job) ?>
				<?php else: ?>
					<span class="not-applicable">Desconhecido</span>
				<?php endif ?>
			</td>
			<td><?php echo htmlspecialchars($member->base_level) ?></td>
			<td><?php echo htmlspecialchars($member->job_level) ?></td>
			<td><?php echo number_format($member->devotion) ?></td>
			<td><?php echo htmlspecialchars((string)$member->position) ?></td>
			<td><?php echo htmlspecialchars((string)$member->position_name) ?></td>
			<td>
				<?php if ($member->mode == 17): ?>
					<?php echo htmlspecialchars("Invite/Expel") ?>
				<?php elseif ($member->mode == 16): ?>
					<?php echo htmlspecialchars("Expel") ?>
				<?php elseif ($member->mode == 1): ?>
					<?php echo htmlspecialchars("Invite") ?>
				<?php elseif ($member->mode == 0): ?>
					<span class="not-applicable">Nenhum</span>
				<?php else: ?>
					<span class="not-applicable">Desconhecido</span>
				<?php endif ?>
			</td>
			<td><?php echo number_format($member->guild_tax) ?>%</td>
			<td><?php echo htmlspecialchars($member->lastlogin) ?></td>
		</tr>
		<?php endforeach ?>
	</table></div>
<?php else: ?>
	<p>Esta guild não tem membros.</p>
<?php endif ?>
<h3>Expulsões de “<?php echo htmlspecialchars($guild->name) ?>”</h3>
<?php if ($expulsions): ?>
	<p><?php echo htmlspecialchars($guild->name) ?> has <?php echo count($expulsions) ?> member expulsion(s).</p>
	<div class="table-wrap"><table class="vertical-table">
		<tr>
			<th>ID da conta</th>
			<th>Personagem</th>
			<th>Motivo da expulsão</th>
		</tr>
		<?php foreach ($expulsions AS $expulsion): ?>
		<tr>
			<td align="right">
				<?php if ($auth->allowedToViewAccount): ?>
					<?php echo $this->linkToAccount($expulsion->account_id, $expulsion->account_id) ?>
				<?php else: ?>
					<?php echo htmlspecialchars($expulsion->account_id) ?>
				<?php endif ?>
			</td>
			<td><?php echo htmlspecialchars($expulsion->name) ?></td>
			<td>
			<?php if($expulsion->mes): ?>
				<?php echo htmlspecialchars($expulsion->mes) ?>
			<?php else: ?>
				<span class="not-applicable">Nenhum</span>
			<?php endif ?>
			</td>
		</tr>
		<?php endforeach ?>
	</table></div>
<?php else: ?>
	<p>Esta guild não tem expulsões.</p>
<?php endif ?>
<?php if (!Flux::config('GStorageLeaderOnly') || $amOwner || $auth->allowedToViewGuild): ?>
	<h3>Storage da guild “<?php echo htmlspecialchars($guild->name) ?>”</h3>
	<?php if (Flux::config('GStorageLeaderOnly')): ?>
		<p>Nota: os itens do storage da guild só são visíveis para você, o líder.</p>
	<?php endif ?>
	<?php if ($items): ?>
		<p><?php echo htmlspecialchars($guild->name) ?> has <?php echo count($items) ?> guild storage item(s).</p>
		<div class="table-wrap"><table class="vertical-table">
			<tr>
				<th>ID</th>
				<th colspan="2">Nome</th>
				<th>Qtd.</th>
				<th>Identificado</th>
				<th>Quebrado</th>
				<th>Slot 1</th>
				<th>Slot 2</th>
				<th>Slot 3</th>
				<th>Slot 4</th>
				<?php if($server->isRenewal): ?>
					<th><?php echo htmlspecialchars(Flux::message('ItemRandOptionsLabel')) ?></th>
				<?php endif ?>
				<th>Extra</th>
				</th>
			</tr>
			<?php foreach ($items AS $item): ?>
			<?php $icon = $this->iconImage($item->nameid) ?>
			<tr>
				<td align="right"><?php echo $this->linkToItem($item->nameid, $item->nameid) ?></td>
				<?php if ($icon): ?>
				<td><img src="<?php echo htmlspecialchars($icon) ?>" /></td>
				<?php endif ?>
				<td<?php if (!$icon) echo ' colspan="2"' ?><?php if ($item->cardsOver) echo ' class="overslotted' . $item->cardsOver . '"'; else echo ' class="normalslotted"' ?>>
					<?php if ($item->refine > 0): ?>
						+<?php echo htmlspecialchars($item->refine) ?>
					<?php endif ?>
					<?php if ($item->card0 == 255 && intval($item->card1/1280) > 0): ?>
                        <?php $itemcard1 = intval($item->card1/1280); ?>
                        <?php for ($i = 0; $i < $itemcard1; $i++): ?>
							Muito
						<?php endfor ?>
						Strong
					<?php endif ?>
					<?php if ($item->card0 == 254 || $item->card0 == 255): ?>
						<?php if ($item->char_name): ?>
							<?php if ($auth->actionAllowed('character', 'view') && ($isMine || (!$isMine && $auth->allowedToViewCharacter))): ?>
								<?php echo $this->linkToCharacter($item->char_id, $item->char_name, $session->serverName) . "'s" ?>
							<?php else: ?>
								<?php echo htmlspecialchars($item->char_name . "'s") ?>
							<?php endif ?>
						<?php else: ?>
							<span class="not-applicable"><?php echo htmlspecialchars(Flux::message('UnknownLabel')) ?></span>'s
						<?php endif ?>
					<?php endif ?>
					<?php if ($item->card0 == 255 && array_key_exists($item->card1%1280, $itemAttributes)): ?>
						<?php echo htmlspecialchars($itemAttributes[$item->card1%1280]) ?>
					<?php endif ?>
					<?php if ($item->name_english): ?>
						<span class="item_name"><?php echo htmlspecialchars($item->name_english) ?></span>
					<?php else: ?>
						<span class="not-applicable">Item desconhecido</span>
					<?php endif ?>
					<?php if ($item->slots): ?>
						<?php echo htmlspecialchars(' [' . $item->slots . ']') ?>
					<?php endif ?>
				</td>
				<td><?php echo number_format($item->amount) ?></td>
				<td>
					<?php if ($item->identify): ?>
						<span class="identified yes">Yes</span>
					<?php else: ?>
						<span class="identified no">No</span>
					<?php endif ?>
				</td>
				<td>
					<?php if ($item->attribute): ?>
						<span class="broken yes">Yes</span>
					<?php else: ?>
						<span class="broken no">No</span>
					<?php endif ?>
				</td>
				<td>
					<?php if($item->card0 && ($item->type == $type_list['armor'] || $item->type == $type_list['weapon']) && $item->card0 != 254 && $item->card0 != 255 && $item->card0 != -256): ?>
						<?php if (!empty($cards[$item->card0])): ?>
							<?php echo $this->linkToItem($item->card0, $cards[$item->card0]) ?>
						<?php else: ?>
							<?php echo $this->linkToItem($item->card0, $item->card0) ?>
						<?php endif ?>
					<?php else: ?>
						<span class="not-applicable">Nenhum</span>
					<?php endif ?>
				</td>
				<td>
					<?php if($item->card1 && ($item->type == $type_list['armor'] || $item->type == $type_list['weapon']) && $item->card0 != 255 && $item->card0 != -256): ?>
						<?php if (!empty($cards[$item->card1])): ?>
							<?php echo $this->linkToItem($item->card1, $cards[$item->card1]) ?>
						<?php else: ?>
							<?php echo $this->linkToItem($item->card1, $item->card1) ?>
						<?php endif ?>
					<?php else: ?>
						<span class="not-applicable">Nenhum</span>
					<?php endif ?>
				</td>
				<td>
					<?php if($item->card2 && ($item->type == $type_list['armor'] || $item->type == $type_list['weapon']) && $item->card0 != 254 && $item->card0 != 255 && $item->card0 != -256): ?>
						<?php if (!empty($cards[$item->card2])): ?>
							<?php echo $this->linkToItem($item->card2, $cards[$item->card2]) ?>
						<?php else: ?>
							<?php echo $this->linkToItem($item->card2, $item->card2) ?>
						<?php endif ?>
					<?php else: ?>
						<span class="not-applicable">Nenhum</span>
					<?php endif ?>
				</td>
				<td>
					<?php if($item->card3 && ($item->type == $type_list['armor'] || $item->type == $type_list['weapon']) && $item->card0 != 254 && $item->card0 != 255 && $item->card0 != -256): ?>
						<?php if (!empty($cards[$item->card3])): ?>
							<?php echo $this->linkToItem($item->card3, $cards[$item->card3]) ?>
						<?php else: ?>
							<?php echo $this->linkToItem($item->card3, $item->card3) ?>
						<?php endif ?>
					<?php else: ?>
						<span class="not-applicable">Nenhum</span>
					<?php endif ?>
				</td>
				<?php if($server->isRenewal): ?>
					<td>
						<?php if($item->rndopt): ?>
							<ul>
								<?php foreach($item->rndopt as $rndopt) echo "<li>".$this->itemRandOption($rndopt[0], $rndopt[1])."</li>"; ?>
							</ul>
						<?php else: ?>
							<span class="not-applicable">Nenhum</span>
						<?php endif ?>
					</td>
				<?php endif ?>
				<td>
					<?php if($item->bound == 1):?>
						Vinculado à conta
					<?php elseif($item->bound == 2):?>
						Vinculado à guild
					<?php elseif($item->bound == 3):?>
						Vinculado ao grupo
					<?php elseif($item->bound == 4):?>
						Vinculado ao personagem
					<?php else:?>
							<span class="not-applicable">Nenhum</span>
					<?php endif ?>
				</td>
			</tr>
			<?php endforeach ?>
		</table></div>
	<?php else: ?>
		<p>O storage da guild está vazio.</p>
	<?php endif ?>
<?php endif ?>
<?php else: ?>
<p>Guild não encontrada. <a href="javascript:history.go(-1)">Voltar</a>.</p>
<?php endif ?>
