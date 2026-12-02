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
