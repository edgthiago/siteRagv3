<?php if (!defined('FLUX_ROOT')) exit; ?>
<?php if ($char): ?>
<?php $na = '<span class="not-applicable">Nenhum</span>'; ?>
<div class="profile-head">
	<?php if ($image=$this->jobImage($char->gender, $char->char_class)): ?>
	<img class="profile-img" src="<?php echo $image ?>" alt="" />
	<?php endif ?>
	<div>
		<p class="eyebrow"><?php echo ($job=$this->jobClassText($char->char_class)) ? htmlspecialchars($job) : 'Classe desconhecida' ?></p>
		<h2><?php echo htmlspecialchars($char->char_name) ?></h2>
		<p class="profile-sub">
			Nível <?php echo number_format((int)$char->char_base_level) ?> / <?php echo number_format((int)$char->char_job_level) ?>
			&middot;
			<?php if ($char->char_online): ?><span class="online">Online</span><?php else: ?><span class="offline">Offline</span><?php endif ?>
			&middot;
			Conta:
			<?php if ($isMine): ?>
				<a href="<?php echo $this->url('account', 'view') ?>"><?php echo htmlspecialchars($char->userid) ?></a>
			<?php else: ?>
				<?php echo $this->linkToAccount($char->char_account_id, $char->userid) ?>
			<?php endif ?>
		</p>
	</div>
</div>

<ul class="stat-chips">
	<?php foreach (array('STR'=>'str','AGI'=>'agi','VIT'=>'vit','INT'=>'int','DEX'=>'dex','LUK'=>'luk') as $statName => $statKey): $prop = 'char_'.$statKey; ?>
	<li><strong><?php echo number_format((int)$char->$prop) ?></strong><span><?php echo $statName ?></span></li>
	<?php endforeach ?>
</ul>

<div class="kv-card"><div class="kv-grid">
	<div class="kv"><div class="kv-label">ID do personagem</div><div class="kv-value"><?php echo htmlspecialchars($char->char_id) ?></div></div>
	<div class="kv"><div class="kv-label">ID da conta</div><div class="kv-value"><?php echo $auth->allowedToSeeAccountID ? htmlspecialchars($char->char_account_id) : $na ?></div></div>
	<div class="kv"><div class="kv-label">Slot</div><div class="kv-value"><?php echo number_format($char->char_num+1) ?></div></div>
	<div class="kv"><div class="kv-label">EXP base</div><div class="kv-value"><?php echo number_format($char->char_base_exp) ?></div></div>
	<div class="kv"><div class="kv-label">EXP classe</div><div class="kv-value"><?php echo number_format($char->char_job_exp) ?></div></div>
	<div class="kv"><div class="kv-label">Zeny</div><div class="kv-value"><?php echo number_format((int)$char->char_zeny) ?></div></div>
	<div class="kv"><div class="kv-label">HP</div><div class="kv-value"><?php echo number_format((int)$char->char_hp) ?> / <?php echo number_format((int)$char->char_max_hp) ?></div></div>
	<div class="kv"><div class="kv-label">SP</div><div class="kv-value"><?php echo number_format((int)$char->char_sp) ?> / <?php echo number_format((int)$char->char_max_sp) ?></div></div>
	<div class="kv"><div class="kv-label">Pontos de status</div><div class="kv-value"><?php echo number_format((int)$char->char_status_point) ?></div></div>
	<div class="kv"><div class="kv-label">Pontos de skill</div><div class="kv-value"><?php echo number_format((int)$char->char_skill_point) ?></div></div>
	<div class="kv"><div class="kv-label">Mortes</div><div class="kv-value"><?php echo number_format((int)$char->death_count) ?></div></div>
	<div class="kv"><div class="kv-label">Guild</div><div class="kv-value">
		<?php if ($char->guild_name): ?>
			<?php if ($char->emblem): ?><img class="emblem-sm" src="<?php echo $this->emblem($char->guild_id) ?>" alt="" /><?php endif ?>
			<?php if ($auth->actionAllowed('guild', 'view')): ?><?php echo $this->linkToGuild($char->guild_id, $char->guild_name) ?><?php else: ?><?php echo htmlspecialchars($char->guild_name) ?><?php endif ?>
		<?php else: ?><?php echo $na ?><?php endif ?>
	</div></div>
	<div class="kv"><div class="kv-label">Cargo na guild</div><div class="kv-value"><?php echo $char->guild_position ? htmlspecialchars($char->guild_position) : $na ?></div></div>
	<div class="kv"><div class="kv-label">Taxa da guild</div><div class="kv-value"><?php echo number_format($char->guild_tax) ?>%</div></div>
	<div class="kv"><div class="kv-label">Grupo</div><div class="kv-value"><?php echo $char->party_name ? htmlspecialchars($char->party_name) : $na ?></div></div>
	<div class="kv"><div class="kv-label">Líder do grupo</div><div class="kv-value">
		<?php if ($char->party_leader_name): ?>
			<?php if ($auth->allowedToViewCharacter): ?><?php echo $this->linkToCharacter($char->party_leader_id, $char->party_leader_name) ?><?php else: ?><?php echo htmlspecialchars($char->party_leader_name) ?><?php endif ?>
		<?php else: ?><?php echo $na ?><?php endif ?>
	</div></div>
	<div class="kv"><div class="kv-label">Pet</div><div class="kv-value"><?php echo $char->pet_name ? htmlspecialchars($char->pet_name).' ('.htmlspecialchars($char->pet_mob_name).')' : $na ?></div></div>
	<div class="kv"><div class="kv-label">Homúnculo</div><div class="kv-value"><?php echo $char->homun_name ? htmlspecialchars($char->homun_name).' ('.htmlspecialchars($this->homunClassText($char->homun_class)).')' : $na ?></div></div>
	<?php foreach (array('partner'=>'Parceiro','child'=>'Filho','mother'=>'Mãe','father'=>'Pai') as $rel => $relLabel): $relName = $rel.'_name'; $relId = $rel.'_id'; ?>
	<div class="kv"><div class="kv-label"><?php echo $relLabel ?></div><div class="kv-value">
		<?php if ($char->$relName): ?>
			<?php if ($auth->allowedToViewCharacter): ?><?php echo $this->linkToCharacter($char->$relId, $char->$relName) ?><?php else: ?><?php echo htmlspecialchars($char->$relName) ?><?php endif ?>
		<?php else: ?><?php echo $na ?><?php endif ?>
	</div></div>
	<?php endforeach ?>
</div></div>

<?php if ($char->party_name): ?>
<h3>Outros membros do grupo de <?php echo htmlspecialchars($char->party_name) ?></h3>
	<?php if ($partyMembers): ?>
		<p><?php echo htmlspecialchars($char->party_name) ?> has <?php echo count($partyMembers) ?> other party member(s) besides <?php echo htmlspecialchars($char->char_name) ?>.</p>
		<div class="table-wrap"><table class="vertical-table">
			<tr>
				<th>Personagem</th>
				<th>Classe</th>
				<th>Nível base</th>
				<th>Nível classe</th>
				<th colspan="2">Guild</th>
				<th>Status</th>
			</tr>
			<?php foreach ($partyMembers as $partyMember): ?>
			<tr>
				<td align="right">
					<?php if ($auth->allowedToViewCharacter): ?>
						<?php echo $this->linkToCharacter($partyMember->char_id, $partyMember->name) ?>
					<?php else: ?>
						<?php echo htmlspecialchars($partyMember->name) ?>
					<?php endif ?>
				</td>
				<td>
					<?php if ($job=$this->jobClassText($partyMember->class)): ?>
						<?php echo htmlspecialchars($job) ?>
					<?php else: ?>
						<span class="not-applicable">Desconhecido</span>
					<?php endif ?>
				</td>
				<td><?php echo number_format((int)$partyMember->base_level) ?></td>
				<td><?php echo number_format((int)$partyMember->job_level) ?></td>
				<?php if ($partyMember->guild_name): ?>
					<?php if ($partyMember->emblem): ?>
						<td width="24"><img src="<?php echo $this->emblem($partyMember->guild_id) ?>" /></td>
						<td>
							<?php if (($auth->actionAllowed('guild', 'view') && $partyMember->guild_id == $char->guild_id) || $auth->allowedToViewGuild): ?>
								<?php echo $this->linkToGuild($partyMember->guild_id, $partyMember->guild_name) ?>
							<?php else: ?>
								<?php echo htmlspecialchars($partyMember->guild_name) ?>
							<?php endif ?>
						</td>
					<?php else: ?>
						<td colspan="2">
							<?php if (($auth->actionAllowed('guild', 'view') && $partyMember->guild_id == $char->guild_id) || $auth->allowedToViewGuild): ?>
								<?php echo $this->linkToGuild($partyMember->guild_id, $partyMember->guild_name) ?>
							<?php else: ?>
								<?php echo htmlspecialchars($partyMember->guild_name) ?>
							<?php endif ?>
						</td>
					<?php endif ?>
				<?php else: ?>	
					<td colspan="2" align="center"><span class="not-applicable">Nenhum</span></td>
				<?php endif ?>
				<td>
					<?php if ($partyMember->online): ?>
						<span class="online">Online</span>
					<?php else: ?>
						<span class="offline">Offline</span>
					<?php endif ?>
				</td>
			</tr>
			<?php endforeach ?>
		</table></div>
	<?php else: ?>
		<p>Não há outros membros neste grupo.</p>
	<?php endif ?>
<?php endif ?>
<h3>Amigos de <?php echo htmlspecialchars($char->char_name) ?></h3>
<?php if ($friends): ?>
	<p><?php echo htmlspecialchars($char->char_name) ?> has <?php echo count($friends) ?> friend(s).</p>
	<div class="table-wrap"><table class="vertical-table">
		<tr>
			<th>Personagem</th>
			<th>Classe</th>
			<th>Nível base</th>
			<th>Nível classe</th>
			<th colspan="2">Guild</th>
			<th>Status</th>
		</tr>
		<?php foreach ($friends as $friend): ?>
		<tr>
			<td align="right">
				<?php if ($auth->allowedToViewCharacter): ?>
					<?php echo $this->linkToCharacter($friend->char_id, $friend->name) ?>
				<?php else: ?>
					<?php echo htmlspecialchars($friend->name) ?>
				<?php endif ?>
			</td>
			<td>
				<?php if ($job=$this->jobClassText($friend->class)): ?>
					<?php echo htmlspecialchars($job) ?>
				<?php else: ?>
					<span class="not-applicable">Desconhecido</span>
				<?php endif ?>
			</td>
			<td><?php echo number_format((int)$friend->base_level) ?></td>
			<td><?php echo number_format((int)$friend->job_level) ?></td>
			<?php if ($friend->guild_name): ?>
				<?php if ($friend->emblem): ?>
				<td><img src="<?php echo $this->emblem($friend->guild_id) ?>" /></td>
				<?php endif ?>
				<td<?php if (!$friend->emblem) echo ' colspan="2"' ?>>
					<?php if (($auth->actionAllowed('guild', 'view') && $friend->guild_id == $char->guild_id) || $auth->allowedToViewGuild): ?>
						<?php echo $this->linkToGuild($friend->guild_id, $friend->guild_name) ?>
					<?php else: ?>
						<?php echo htmlspecialchars($friend->guild_name) ?>
					<?php endif ?>
				</td>
			<?php else: ?>	
				<td colspan="2"><span class="not-applicable">Nenhum</span></td>
			<?php endif ?>
			<td>
				<?php if ($friend->online): ?>
					<span class="online">Online</span>
				<?php else: ?>
					<span class="offline">Offline</span>
				<?php endif ?>
			</td>
		</tr>
		<?php endforeach ?>
	</table></div>
<?php else: ?>
	<p><?php echo htmlspecialchars($char->char_name) ?> has no friends.</p>
<?php endif ?>

<h3>Inventário de <?php echo htmlspecialchars($char->char_name) ?></h3>
<?php if ($items): ?>
	<p><?php echo htmlspecialchars($char->char_name) ?> has <?php echo count($items) ?> inventory item(s).</p>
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
		</tr>
		<?php foreach ($items AS $item): ?>
		<?php $icon = $this->iconImage($item->nameid) ?>
		<tr<?php if ($item->equip) echo ' class="equipped"' ?>>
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
	<p>Este personagem não tem itens no inventário.</p>
<?php endif ?>

<h3>Carrinho de <?php echo htmlspecialchars($char->char_name) ?></h3>
<?php if ($cart_items): ?>
	<p><?php echo htmlspecialchars($char->char_name) ?> has <?php echo count($cart_items) ?> cart inventory item(s).</p>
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
		<?php foreach ($cart_items AS $cart_item): ?>
		<?php $icon = $this->iconImage($cart_item->nameid) ?>
		<tr>
			<td align="right"><?php echo $this->linkToItem($cart_item->nameid, $cart_item->nameid) ?></td>
			<?php if ($icon): ?>
			<td><img src="<?php echo htmlspecialchars($icon) ?>" /></td>
			<?php endif ?>
			<td<?php if (!$icon) echo ' colspan="2"' ?><?php if ($item->cardsOver) echo ' class="overslotted' . $item->cardsOver . '"'; else echo ' class="normalslotted"' ?>>
				<?php if ($cart_item->refine > 0): ?>
					+<?php echo htmlspecialchars($cart_item->refine) ?>
				<?php endif ?>
				<?php if ($cart_item->card0 == 255 && intval($cart_item->card1/1280) > 0): ?>
                    <?php $itemcard1 = intval($cart_item->card1/1280); ?>
					<?php for ($i = 0; $i < $itemcard1; $i++): ?>
						Muito
					<?php endfor ?>
					Strong
				<?php endif ?>
				<?php if ($cart_item->card0 == 254 || $cart_item->card0 == 255): ?>
					<?php if ($cart_item->char_name): ?>
						<?php if ($auth->actionAllowed('character', 'view') && ($isMine || (!$isMine && $auth->allowedToViewCharacter))): ?>
							<?php echo $this->linkToCharacter($cart_item->char_id, $cart_item->char_name, $session->serverName) . "'s" ?>
						<?php else: ?>
							<?php echo htmlspecialchars($cart_item->char_name . "'s") ?>
						<?php endif ?>
					<?php else: ?>
						<span class="not-applicable"><?php echo htmlspecialchars(Flux::message('UnknownLabel')) ?></span>'s
					<?php endif ?>
				<?php endif ?>
				<?php if ($item->card0 == 255 && array_key_exists($item->card1%1280, $itemAttributes)): ?>
					<?php echo htmlspecialchars($itemAttributes[$item->card1%1280]) ?>
				<?php endif ?>
				<?php if ($cart_item->name_english): ?>
					<span class="item_name"><?php echo htmlspecialchars($cart_item->name_english) ?></span>
				<?php else: ?>
					<span class="not-applicable">Item desconhecido</span>
				<?php endif ?>
				<?php if ($cart_item->slots): ?>
					<?php echo htmlspecialchars(' [' . $cart_item->slots . ']') ?>
				<?php endif ?>
			</td>
			<td><?php echo number_format($cart_item->amount) ?></td>
			<td>
				<?php if ($cart_item->identify): ?>
					<span class="identified yes">Yes</span>
				<?php else: ?>
					<span class="identified no">No</span>
				<?php endif ?>
			</td>
			<td>
				<?php if ($cart_item->attribute): ?>
					<span class="broken yes">Yes</span>
				<?php else: ?>
					<span class="broken no">No</span>
				<?php endif ?>
			</td>
			<td>
				<?php if($cart_item->card0 && ($cart_item->type == $type_list['armor'] || $cart_item->type == $type_list['weapon']) && $cart_item->card0 != 254 && $cart_item->card0 != 255 && $cart_item->card0 != -256): ?>
					<?php if (!empty($cart_cards[$cart_item->card0])): ?>
						<?php echo $this->linkToItem($cart_item->card0, $cart_cards[$cart_item->card0]) ?>
					<?php else: ?>
						<?php echo $this->linkToItem($cart_item->card0, $cart_item->card0) ?>
					<?php endif ?>
				<?php else: ?>
					<span class="not-applicable">Nenhum</span>
				<?php endif ?>
			</td>
			<td>
				<?php if($cart_item->card1 && ($cart_item->type == $type_list['armor'] || $cart_item->type == $type_list['weapon']) && $cart_item->card0 != 255 && $cart_item->card0 != -256): ?>
					<?php if (!empty($cart_cards[$cart_item->card1])): ?>
						<?php echo $this->linkToItem($cart_item->card1, $cart_cards[$cart_item->card1]) ?>
					<?php else: ?>
						<?php echo $this->linkToItem($cart_item->card1, $cart_item->card1) ?>
					<?php endif ?>
				<?php else: ?>
					<span class="not-applicable">Nenhum</span>
				<?php endif ?>
			</td>
			<td>
				<?php if($cart_item->card2 && ($cart_item->type == $type_list['armor'] || $cart_item->type == $type_list['weapon']) && $cart_item->card0 != 254 && $cart_item->card0 != 255 && $cart_item->card0 != -256): ?>
					<?php if (!empty($cart_cards[$cart_item->card2])): ?>
						<?php echo $this->linkToItem($cart_item->card2, $cart_cards[$cart_item->card2]) ?>
					<?php else: ?>
						<?php echo $this->linkToItem($cart_item->card2, $cart_item->card2) ?>
					<?php endif ?>
				<?php else: ?>
					<span class="not-applicable">Nenhum</span>
				<?php endif ?>
			</td>
			<td>
				<?php if($cart_item->card3 && ($cart_item->type == $type_list['armor'] || $cart_item->type == $type_list['weapon']) && $cart_item->card0 != 254 && $cart_item->card0 != 255 && $cart_item->card0 != -256): ?>
					<?php if (!empty($cart_cards[$cart_item->card3])): ?>
						<?php echo $this->linkToItem($cart_item->card3, $cart_cards[$cart_item->card3]) ?>
					<?php else: ?>
						<?php echo $this->linkToItem($cart_item->card3, $cart_item->card3) ?>
					<?php endif ?>
				<?php else: ?>
					<span class="not-applicable">Nenhum</span>
				<?php endif ?>
			</td>
			<?php if($server->isRenewal): ?>
				<td>
					<?php if($cart_item->rndopt): ?>
						<ul>
							<?php foreach($cart_item->rndopt as $rndopt) echo "<li>".$this->itemRandOption($rndopt[0], $rndopt[1])."</li>"; ?>
						</ul>
					<?php else: ?>
						<span class="not-applicable">Nenhum</span>
					<?php endif ?>
				</td>
			<?php endif ?>
			<td>
			<?php if($cart_item->bound == 1):?>
				Vinculado à conta
			<?php elseif($cart_item->bound == 2):?>
				Vinculado à guild
			<?php elseif($cart_item->bound == 3):?>
				Vinculado ao grupo
			<?php elseif($cart_item->bound == 4):?>
				Vinculado ao personagem
			<?php else:?>
					<span class="not-applicable">Nenhum</span>
			<?php endif ?>
			</td>
		</tr>
		<?php endforeach ?>
	</table></div>
<?php else: ?>
	<p>Este personagem não tem itens no carrinho.</p>
<?php endif ?>

<?php else: ?>
<p>Personagem não encontrado. <a href="javascript:history.go(-1)">Voltar</a>.</p>
<?php endif ?>
