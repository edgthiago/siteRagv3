<?php
/**
 * RagnaVerse: lista de mapas e dos monstros que nascem em cada um (pre-renovacao).
 * Le C:\rathena\db\map_index.txt (id do mapa) e os scripts de spawn listados em
 * npc\pre-re\scripts_monsters.conf (so os que o servidor realmente carrega).
 * Resultado em cache (data\tmp do FluxCP), refeito sozinho quando algum arquivo muda.
 */
if (!defined('FLUX_ROOT')) exit;

function ragnaRathenaDir() {
	$d = getenv('RATHENA_DIR');
	return rtrim($d ? $d : 'C:\\rathena', '\\/');
}

function ragnaMapData() {
	$rd    = ragnaRathenaDir();
	$index = $rd . '/db/map_index.txt';
	$conf  = $rd . '/npc/pre-re/scripts_monsters.conf';
	if (!is_readable($index) || !is_readable($conf)) return null;

	$files = array();
	foreach (file($conf, FILE_IGNORE_NEW_LINES) as $line) {
		if (preg_match('#^\s*npc:\s*(\S+)#', $line, $m)) $files[] = $rd . '/' . $m[1];
	}
	$sig = filemtime($index) . ':' . filemtime($conf);
	foreach ($files as $f) $sig .= ':' . (is_file($f) ? filemtime($f) : 0);
	$sig = md5($sig);

	$cache = FLUX_DATA_DIR . '/tmp/ragnaverse-maps.json';
	if (is_readable($cache)) {
		$c = json_decode((string) file_get_contents($cache), true);
		if (is_array($c) && isset($c['sig']) && $c['sig'] === $sig) return $c['maps'];
	}

	$maps = array();
	$next = 1;
	foreach (file($index, FILE_IGNORE_NEW_LINES) as $line) {
		$line = trim($line);
		if ($line === '' || strpos($line, '//') === 0) continue;
		if (preg_match('/^(\S+)(?:\s+(\d+))?$/', $line, $m)) {
			$id = isset($m[2]) ? (int) $m[2] : $next;
			$maps[$m[1]] = array('id' => $id, 'mobs' => array());
			$next = $id + 1;
		}
	}
	foreach ($files as $f) {
		if (!is_readable($f)) continue;
		foreach (file($f, FILE_IGNORE_NEW_LINES) as $line) {
			if (preg_match('/^([A-Za-z0-9_\-@.]+)(?:,-?\d+)*\t(?:boss_)?monster\t[^\t]*\t(\d+),(\d+)/', $line, $m)) {
				if (!isset($maps[$m[1]])) continue;   // mapa fora do map_index: ignora
				$mob = (int) $m[2];
				$maps[$m[1]]['mobs'][$mob] = (isset($maps[$m[1]]['mobs'][$mob]) ? $maps[$m[1]]['mobs'][$mob] : 0) + (int) $m[3];
			}
		}
	}
	@file_put_contents($cache, json_encode(array('sig' => $sig, 'maps' => $maps)));
	return $maps;
}

/** Tipo do mapa em portugues (so pelo nome interno; ajuda a filtrar). */
function ragnaMapKind($name) {
	if (preg_match('/_dun|_tower|abbey|abyss|thor_v|treasure|force_|anthell|moc_pryd|in_sphinx|odin_tem|orcsdun|prt_sew|gl_cas|ra_san|yggdrasil|jupe|e_tower|c_tower|beach_dun|gef_dun/', $name)) return 'Dungeon';
	if (preg_match('/_fild/', $name)) return 'Campo';
	return 'Cidade/outros';
}
