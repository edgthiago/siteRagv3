<?php
if (!defined('FLUX_ROOT')) exit;

$title = 'Mapa';
require_once FLUX_MODULE_DIR . '/map/mapdata.inc';

$mapName = (string) $params->get('map');
$mapData = ragnaMapData();
$map     = null;
$mobs    = array();

if ($mapData !== null && preg_match('/^[A-Za-z0-9_\-@.]+$/', $mapName) && isset($mapData[$mapName])) {
	$map   = $mapData[$mapName];
	$title = 'Mapa ' . $mapName;
	if ($map['mobs']) {
		$ids = array_keys($map['mobs']);
		$in  = implode(',', array_fill(0, count($ids), '?'));
		$tbl = "{$server->charMapDatabase}.mob_db";
		$sth = $server->connection->getStatement("SELECT ID AS id, name_english, level, HP AS hp, base_exp, job_exp, mvp_exp FROM $tbl WHERE ID IN ($in)");
		$sth->execute($ids);
		foreach ($sth->fetchAll() as $r) {
			$mobs[] = array('id' => (int) $r->id, 'name' => $r->name_english, 'level' => (int) $r->level, 'hp' => (int) $r->hp,
				'base_exp' => (int) $r->base_exp, 'job_exp' => (int) $r->job_exp, 'mvp' => ((int) $r->mvp_exp) > 0, 'amount' => $map['mobs'][(int) $r->id]);
		}
		usort($mobs, function ($a, $b) { return $a['level'] <=> $b['level'] ?: strcmp($a['name'], $b['name']); });
	}
}
