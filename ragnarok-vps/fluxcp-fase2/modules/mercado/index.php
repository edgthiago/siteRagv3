<?php
if (!defined('FLUX_ROOT')) exit;

$title = 'Mercado';
require_once 'Flux/TemporaryTable.php';

// Tabela de itens (pre-renovacao: item_db + item_db2), igual ao modulo vending.
$fromTables = $server->isRenewal
	? array("{$server->charMapDatabase}.item_db_re", "{$server->charMapDatabase}.item_db2_re")
	: array("{$server->charMapDatabase}.item_db", "{$server->charMapDatabase}.item_db2");
$tempItems = new Flux_TemporaryTable($server->connection, "{$server->charMapDatabase}.items", $fromTables);

$busca = trim((string) $params->get('item'));
$where = '';
$bind  = array();
if ($busca !== '') {
	if (ctype_digit($busca)) { $where = 'WHERE (ci.nameid = ? OR items.name_english LIKE ?)'; $bind = array((int) $busca, "%$busca%"); }
	else                     { $where = 'WHERE items.name_english LIKE ?';                     $bind = array("%$busca%"); }
}

$from = "FROM vending_items vi
	JOIN vendings v ON v.id = vi.vending_id
	JOIN cart_inventory ci ON ci.id = vi.cartinventory_id
	LEFT JOIN items ON items.id = ci.nameid
	LEFT JOIN {$server->charMapDatabase}.`char` c ON c.char_id = v.char_id ";

// Total de itens a venda (para o paginador e para a mensagem de "nenhuma loja").
$sth = $server->connection->getStatement("SELECT COUNT(*) AS total $from $where");
$sth->execute($bind);
$total = (int) $sth->fetch()->total;

$sth = $server->connection->getStatement('SELECT COUNT(*) AS total FROM vending_items');
$sth->execute();
$totalAll = (int) $sth->fetch()->total;

$paginator = $this->getPaginator($total);
$paginator->setSortableColumns(array('item_name' => 'asc', 'price', 'amount', 'map'));

$sql = "SELECT items.name_english AS item_name, ci.nameid, ci.refine, ci.card0, ci.card1, ci.card2, ci.card3, items.slots,
		vi.amount, vi.price, v.id AS vending_id, v.title, v.map, v.x, v.y, c.name AS char_name $from $where";
$sql = $paginator->getSQL($sql);
$sth = $server->connection->getStatement($sql);
$sth->execute($bind);
$rows = $sth->fetchAll();

// ---- Mural de lojas (?module=mercado&ver=lojas): uma carta por loja aberta ----
// autotrade = 1: a loja continua aberta com o vendedor desconectado (@autotrade).
$ver   = $params->get('ver') === 'lojas' ? 'lojas' : 'itens';
$lojas = array();
if ($ver === 'lojas') {
	$sth = $server->connection->getStatement(
		"SELECT v.id, v.title, v.map, v.x, v.y, v.autotrade, c.name AS char_name,
		        COUNT(vi.cartinventory_id) AS n, MIN(vi.price) AS pmin
		   FROM vendings v
		   LEFT JOIN vending_items vi ON vi.vending_id = v.id
		   LEFT JOIN {$server->charMapDatabase}.`char` c ON c.char_id = v.char_id
		  GROUP BY v.id, v.title, v.map, v.x, v.y, v.autotrade, c.name
		  ORDER BY v.autotrade ASC, n DESC
		  LIMIT 60");
	$sth->execute();
	foreach ($sth->fetchAll() as $l) { $lojas[(int) $l->id] = array('loja' => $l, 'itens' => array()); }
	if ($lojas) {
		// ate 4 itens de cada loja, os mais caros primeiro (o que costuma chamar atencao)
		$ids = array_keys($lojas);
		$in  = implode(',', array_fill(0, count($ids), '?'));
		$sth = $server->connection->getStatement(
			"SELECT vi.vending_id, ci.nameid, ci.refine, items.name_english AS item_name, vi.price
			   FROM vending_items vi
			   JOIN cart_inventory ci ON ci.id = vi.cartinventory_id
			   LEFT JOIN items ON items.id = ci.nameid
			  WHERE vi.vending_id IN ($in)
			  ORDER BY vi.price DESC");
		$sth->execute($ids);
		foreach ($sth->fetchAll() as $it) {
			$k = (int) $it->vending_id;
			if (isset($lojas[$k]) && count($lojas[$k]['itens']) < 4) { $lojas[$k]['itens'][] = $it; }
		}
	}
}

