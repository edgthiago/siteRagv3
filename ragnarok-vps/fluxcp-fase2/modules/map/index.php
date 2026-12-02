<?php
if (!defined('FLUX_ROOT')) exit;

$title = 'Mapas';
require_once FLUX_MODULE_DIR . '/map/mapdata.inc';

$mapData = ragnaMapData();
$maps    = array();
$busca   = trim((string) $params->get('name'));
$soMobs  = $params->get('todos') ? false : true;     // por padrao so mapas com monstros
$page    = max(1, (int) $params->get('p'));
$perPage = 40;
$total   = 0;
$pages   = 1;

if ($mapData !== null) {
	foreach ($mapData as $name => $m) {
		if ($soMobs && !$m['mobs']) continue;
		if ($busca !== '' && stripos($name, $busca) === false) continue;
		$maps[] = array('name' => $name, 'id' => $m['id'], 'species' => count($m['mobs']), 'amount' => array_sum($m['mobs']), 'kind' => ragnaMapKind($name));
	}
	usort($maps, function ($a, $b) { return strcmp($a['name'], $b['name']); });
	$total = count($maps);
	$pages = max(1, (int) ceil($total / $perPage));
	$page  = min($page, $pages);
	$maps  = array_slice($maps, ($page - 1) * $perPage, $perPage);
}
