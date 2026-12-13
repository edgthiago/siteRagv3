<?php
/**
 * RagnaVerse: "Drops raros" = cartas e itens de MVP obtidos por jogadores.
 * Fonte: tabelas de log do rAthena (mvplog e picklog). Mostra so personagem, item, monstro e data:
 * nunca conta, IP nem grupo. Personagens da equipe (RankingHideGroupLevel) ficam de fora.
 *
 * - MVP: mvplog tem quem matou, o monstro e o item (exato). Precisa de log_mvpdrop: yes.
 * - Cartas: picklog tipo 'P' (jogador pegou do chao) ligado ao registro 'M' (monstro soltou) do mesmo item,
 *   no mesmo mapa, ate 2 minutos antes. Precisa do log de PICKDROP_MONSTER/PLAYER para cartas.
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

try {
	$items = new Flux_TemporaryTable($server->connection, "$db.items", $server->isRenewal
		? array("$db.item_db_re", "$db.item_db2_re") : array("$db.item_db", "$db.item_db2"));
	$mobs  = new Flux_TemporaryTable($server->connection, "$db.monsters", $server->isRenewal
		? array("$db.mob_db_re", "$db.mob_db2_re") : array("$db.mob_db", "$db.mob_db2"));

	// 1) Itens de MVP
	$sth = $server->connection->getStatement(
		"SELECT m.mvp_date AS dt, c.name AS char_name, i.id AS item_id, i.name_english AS item_name, mo.name_english AS mob_name, 'MVP' AS kind
		   FROM $logs.mvplog m
		   JOIN $db.`char` c ON c.char_id = m.kill_char_id
		   JOIN {$server->loginDatabase}.login l ON l.account_id = c.account_id
		   JOIN $db.items i ON i.id = m.prize
		   LEFT JOIN $db.monsters mo ON mo.ID = m.monster_id
		  WHERE m.prize > 0 AND l.group_id IN ($ids)
		  ORDER BY m.mvp_date DESC LIMIT $limit");
	$sth->execute();
	foreach ($sth->fetchAll() as $r) $drops[] = $r;

	// 2) Cartas: pegou ('P', quantidade positiva) + quem soltou ('M', do mesmo mapa/item, ate 120 s antes)
	$sth = $server->connection->getStatement(
		"SELECT p.time AS dt, c.name AS char_name, i.id AS item_id, i.name_english AS item_name,
		        (SELECT mo.name_english FROM $logs.picklog d JOIN $db.monsters mo ON mo.ID = d.char_id
		          WHERE d.type = 'M' AND d.nameid = p.nameid AND d.map = p.map
		            AND d.time <= p.time AND d.time >= p.time - INTERVAL 120 SECOND
		          ORDER BY d.time DESC LIMIT 1) AS mob_name,
		        'Carta' AS kind
		   FROM $logs.picklog p
		   JOIN $db.items i ON i.id = p.nameid AND i.type = 'Card'
		   JOIN $db.`char` c ON c.char_id = p.char_id
		   JOIN {$server->loginDatabase}.login l ON l.account_id = c.account_id
		  WHERE p.type = 'P' AND p.amount > 0 AND l.group_id IN ($ids)
		  ORDER BY p.time DESC LIMIT $limit");
	$sth->execute();
	foreach ($sth->fetchAll() as $r) if ($r->mob_name) $drops[] = $r;   // so quando da para saber o monstro

	usort($drops, function ($a, $b) { return strcmp($b->dt, $a->dt); });
	$drops = array_slice($drops, 0, $limit);
}
catch (Exception $e) {
	error_log('drops: ' . $e->getMessage());
	$ok = false;
}
