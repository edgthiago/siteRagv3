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

// ---- Onde upar (?module=map&nivel=N): mapas com mais monstros perto do nivel do personagem ----
// Conta, em cada mapa, os monstros comuns (sem MVP) com nivel entre N-5 e N+8. Fica na lista o mapa em que
// pelo menos metade dos monstros esta nessa faixa. Ordena pela quantidade (mais monstros = mais rapido upar).
// E so uma ajuda calculada com os dados do servidor: nao leva em conta elemento, classe nem dificuldade.
$nivel = (int) $params->get('nivel');
$upar  = array();
if ($mapData !== null && $nivel >= 1 && $nivel <= 99) {
	$min = max(1, $nivel - 5);
	$max = $nivel + 8;
	$ids = array();
	foreach ($mapData as $m) { foreach ($m['mobs'] as $id => $q) { $ids[(int) $id] = true; } }
	$info = array();
	if ($ids) {
		$lista = array_keys($ids);
		$in    = implode(',', array_fill(0, count($lista), '?'));
		$sth   = $server->connection->getStatement("SELECT ID AS id, name_english, level, mvp_exp FROM {$server->charMapDatabase}.mob_db WHERE ID IN ($in)");
		$sth->execute($lista);
		foreach ($sth->fetchAll() as $r) { $info[(int) $r->id] = array('name' => $r->name_english, 'level' => (int) $r->level, 'mvp' => ((int) $r->mvp_exp) > 0); }
	}
	foreach ($mapData as $name => $m) {
		if (!$m['mobs'] || strpos($name, '@') !== false) continue;   // instancias ficam de fora
		if (preg_match('/^(job_|quiz_|sec_|pvp|guild_|bat_|evt_|turbo|ordeal|que_|poring_w)|cas0\d/', $name)) continue;
		$tot = 0; $faixa = 0; $soma = 0; $esp = array();
		foreach ($m['mobs'] as $id => $q) {
			if (!isset($info[$id]) || $info[$id]['mvp']) continue;
			$lv = $info[$id]['level'];
			$tot += $q;
			if ($lv >= $min && $lv <= $max) { $faixa += $q; $soma += $lv * $q; $esp[] = array('name' => $info[$id]['name'], 'level' => $lv, 'q' => $q); }
		}
		if ($faixa < 10 || $faixa * 2 < $tot) continue;
		usort($esp, function ($a, $b) { return $b['q'] - $a['q']; });
		$upar[] = array('name' => $name, 'kind' => ragnaMapKind($name), 'faixa' => $faixa, 'total' => $tot,
			'media' => (int) round($soma / $faixa), 'esp' => array_slice($esp, 0, 3));
	}
	usort($upar, function ($a, $b) { return $b['faixa'] - $a['faixa']; });
	$upar = array_slice($upar, 0, 15);
}

