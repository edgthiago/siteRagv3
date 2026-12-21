<?php
/**
 * RagnaVerse: "Drops raros" = cartas, itens raros (equipamentos etc.) e premios raros de MVP obtidos por jogadores.
 * Fonte: tabelas de log do rAthena (mvplog e picklog). Mostra so personagem, item, monstro e data:
 * nunca conta, IP nem grupo. Personagens da equipe (RankingHideGroupLevel) ficam de fora.
 *
 * "Raro" = chance REAL de ate 1% ($raroMax): a chance do mob_db multiplicada pela rate do servidor, lida da
 * configuracao do rAthena. A mesma regra esta em includes/live.php (bloco "Ultimos drops raros" da home).
 *
 * - Cartas: sempre entram. picklog tipo 'P' (jogador pegou, do chao ou por @autoloot) ligado ao registro 'M'
 *   (monstro soltou) do mesmo item, no mesmo mapa, ate 2 minutos antes.
 * - Itens raros (equipamentos etc.): mesmo par 'P' + 'M', e so se a chance real daquele item naquele monstro
 *   for de ate $raroMax. O log do jogo precisa de log_filter 2112 (64 cartas + 2048 itens raros) e rare_items_log.
 * - MVP: mvplog tem quem matou, o monstro e o premio (exato). Precisa de log_mvpdrop: yes. So entra o premio
 *   com chance real de ate $raroMax (com a rate de MVP alta, quase todo premio sai sempre e nao e raro).
 * Configuracao do log: ragnarok-vps/enable-drop-log.ps1.
 */
if (!defined('FLUX_ROOT')) exit;

$title = 'Drops raros';
require_once 'Flux/TemporaryTable.php';

$limit  = 50;
$drops  = array();
$ok     = true;
$groups = AccountLevel::getGroupID((int) Flux::config('RankingHideGroupLevel'), '<');
$ids    = implode(',', array_map('intval', $groups ?: array(0)));
$db     = $server->charMapDatabase;
$logs   = $server->logsDatabase;

$raroMax = 100;   // 1%, na escala do rAthena (10000 = 100%)

// Rates reais: conf/battle/drops.conf e, por cima, conf/import/battle_conf.txt (o que o dono mudou).
$rvConf = array();
$raDir  = getenv('RATHENA_DIR') ?: (DIRECTORY_SEPARATOR === '\\' ? 'C:\\rathena' : '/home/ragnarok/rathena');
foreach (array('/conf/battle/drops.conf', '/conf/import/battle_conf.txt') as $arq) {
	$arq = $raDir . $arq;
	if (is_readable($arq) && preg_match_all('/^\s*(item_(?:rate|drop)_[a-z_]+)\s*:\s*(\d+)/mi', (string) file_get_contents($arq), $mm, PREG_SET_ORDER))
		foreach ($mm as $x) $rvConf[strtolower($x[1])] = (int) $x[2];
}

// Chance real de um drop (10000 = 100%). Mesma escolha de rate do map-server (mob.cpp): cura, usavel, equipamento,
// carta ou comum; e a variante _boss / _mvp conforme o monstro. $k = 'mvp' e o premio de MVP (item_rate_mvp).
$rvChance = function ($base, $k, $mvp = false, $boss = false) use ($rvConf) {
	$suf  = $k === 'mvp' ? '' : ($mvp ? '_mvp' : ($boss ? '_boss' : ''));
	$rate = isset($rvConf["item_rate_$k$suf"]) ? $rvConf["item_rate_$k$suf"] : 100;
	$min  = isset($rvConf["item_drop_{$k}_min"]) ? $rvConf["item_drop_{$k}_min"] : 1;
	$max  = isset($rvConf["item_drop_{$k}_max"]) ? $rvConf["item_drop_{$k}_max"] : 10000;
	return max($min, min($max, (int) floor($base * $rate / 100)));
};
$rvTipo = function ($itemType) {
	$t = strtolower((string) $itemType);
	if ($t === 'healing') return 'heal';
	if ($t === 'usable' || $t === 'cash') return 'use';
	if ($t === 'weapon' || $t === 'armor' || $t === 'petarmor' || $t === 'shadowgear') return 'equip';
	if ($t === 'card') return 'card';
	return 'common';
};
$rvLinha = function ($dt, $char, $itemId, $itemName, $mobName, $kind) {
	$o = new stdClass();
	$o->dt = $dt; $o->char_name = $char; $o->item_id = (int) $itemId; $o->item_name = $itemName; $o->mob_name = $mobName; $o->kind = $kind;
	return $o;
};

try {
	$items = new Flux_TemporaryTable($server->connection, "$db.items", $server->isRenewal
		? array("$db.item_db_re", "$db.item_db2_re") : array("$db.item_db", "$db.item_db2"));
	$mobs  = new Flux_TemporaryTable($server->connection, "$db.monsters", $server->isRenewal
		? array("$db.mob_db_re", "$db.mob_db2_re") : array("$db.mob_db", "$db.mob_db2"));

	// 1) Premios de MVP (so os raros)
	$sth = $server->connection->getStatement(
		"SELECT m.mvp_date AS dt, c.name AS char_name, i.id AS item_id, i.name_english AS item_name, mo.name_english AS mob_name,
		        (CASE WHEN mo.mvpdrop1_item = i.name_aegis THEN mo.mvpdrop1_rate
		              WHEN mo.mvpdrop2_item = i.name_aegis THEN mo.mvpdrop2_rate
		              WHEN mo.mvpdrop3_item = i.name_aegis THEN mo.mvpdrop3_rate END) AS base_rate
		   FROM $logs.mvplog m
		   JOIN $db.`char` c ON c.char_id = m.kill_char_id
		   JOIN {$server->loginDatabase}.login l ON l.account_id = c.account_id
		   JOIN $db.items i ON i.id = m.prize
		   JOIN $db.monsters mo ON mo.ID = m.monster_id
		  WHERE m.prize > 0 AND l.group_id IN ($ids)
		  ORDER BY m.mvp_date DESC LIMIT 300");
	$sth->execute();
	foreach ($sth->fetchAll() as $r) {
		if ($r->base_rate === null || $rvChance((int) $r->base_rate, 'mvp') > $raroMax) continue;
		$drops[] = $rvLinha($r->dt, $r->char_name, $r->item_id, $r->item_name, $r->mob_name, 'MVP');
	}

	// 2) Cartas: pegou ('P', quantidade positiva) + quem soltou ('M', do mesmo mapa/item, ate 120 s antes)
	$sth = $server->connection->getStatement(
		"SELECT p.time AS dt, c.name AS char_name, i.id AS item_id, i.name_english AS item_name,
		        (SELECT mo.name_english FROM $logs.picklog d JOIN $db.monsters mo ON mo.ID = d.char_id
		          WHERE d.type = 'M' AND d.nameid = p.nameid AND d.map = p.map
		            AND d.time <= p.time AND d.time >= p.time - INTERVAL 120 SECOND
		          ORDER BY d.time DESC LIMIT 1) AS mob_name
		   FROM $logs.picklog p
		   JOIN $db.items i ON i.id = p.nameid AND i.type = 'Card'
		   JOIN $db.`char` c ON c.char_id = p.char_id
		   JOIN {$server->loginDatabase}.login l ON l.account_id = c.account_id
		  WHERE p.type = 'P' AND p.amount > 0 AND l.group_id IN ($ids)
		  ORDER BY p.time DESC LIMIT $limit");
	$sth->execute();
	foreach ($sth->fetchAll() as $r) {
		if ($r->mob_name) $drops[] = $rvLinha($r->dt, $r->char_name, $r->item_id, $r->item_name, $r->mob_name, 'Carta');   // so quando da para saber o monstro
	}

	// 3) Itens raros que nao sao carta (equipamentos etc.)
	$sth = $server->connection->getStatement(
		"SELECT p.time AS dt, c.name AS char_name, i.id AS item_id, i.name_english AS item_name, i.name_aegis AS aegis, i.type AS item_type,
		        (SELECT d.char_id FROM $logs.picklog d
		          WHERE d.type = 'M' AND d.nameid = p.nameid AND d.map = p.map
		            AND d.time <= p.time AND d.time >= p.time - INTERVAL 120 SECOND
		          ORDER BY d.time DESC LIMIT 1) AS mob_id
		   FROM $logs.picklog p
		   JOIN $db.items i ON i.id = p.nameid AND i.type <> 'Card'
		   JOIN $db.`char` c ON c.char_id = p.char_id
		   JOIN {$server->loginDatabase}.login l ON l.account_id = c.account_id
		  WHERE p.type = 'P' AND p.amount > 0 AND l.group_id IN ($ids)
		  ORDER BY p.time DESC LIMIT 300");
	$sth->execute();
	$itens  = $sth->fetchAll();
	$mobIds = array();
	foreach ($itens as $r) if ($r->mob_id) $mobIds[(int) $r->mob_id] = true;
	$mobInfo = array();
	if ($mobIds) {
		$cols = 'mo.ID AS mob_id, mo.name_english AS mob_name, mo.class AS mob_class, mo.mode_mvp AS mob_mvp, mo.mvp_exp AS mob_mvpexp';
		for ($n = 1; $n <= 10; $n++) $cols .= ", mo.drop{$n}_item AS d{$n}_item, mo.drop{$n}_rate AS d{$n}_rate";
		$sth = $server->connection->getStatement("SELECT $cols FROM $db.monsters mo WHERE mo.ID IN (" . implode(',', array_keys($mobIds)) . ")");
		$sth->execute();
		foreach ($sth->fetchAll() as $m) $mobInfo[(int) $m->mob_id] = $m;
	}
	foreach ($itens as $r) {
		if (!$r->mob_id || !isset($mobInfo[(int) $r->mob_id])) continue;
		$m = $mobInfo[(int) $r->mob_id];
		$base = 0;   // chance do mob_db deste item neste monstro (a maior, se aparecer em mais de uma posicao)
		for ($n = 1; $n <= 10; $n++) {
			if ($m->{"d{$n}_item"} !== null && $m->{"d{$n}_item"} === $r->aegis) $base = max($base, (int) $m->{"d{$n}_rate"});
		}
		if ($base < 1) continue;
		$ehMvp  = !empty($m->mob_mvp) || (int) $m->mob_mvpexp > 0;
		$ehBoss = strcasecmp((string) $m->mob_class, 'Boss') === 0;
		if ($rvChance($base, $rvTipo($r->item_type), $ehMvp, $ehBoss) > $raroMax) continue;
		$equip = in_array(strtolower((string) $r->item_type), array('weapon', 'armor', 'shadowgear'), true);
		$drops[] = $rvLinha($r->dt, $r->char_name, $r->item_id, $r->item_name, $m->mob_name, $equip ? 'Equipamento' : 'Item');
	}

	usort($drops, function ($a, $b) { return strcmp($b->dt, $a->dt); });
	$drops = array_slice($drops, 0, $limit);
}
catch (Exception $e) {
	error_log('drops: ' . $e->getMessage());
	$ok = false;
}
