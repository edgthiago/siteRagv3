<?php
/**
 * RagnaVerse: ranking geral da Battleground (todos os modos somados).
 */
if (!defined('FLUX_ROOT')) exit;
require __DIR__ . '/comum.inc';

$title  = 'Battleground';
$linhas = array();
$ok     = true;

// Ordenacao: so colunas desta lista (nunca texto do usuario direto no SQL)
$ordens = array(
	'pontos'  => array('Pontos',   'cb.points DESC, cb.win DESC'),
	'vitorias'=> array('Vitorias', 'cb.win DESC, cb.points DESC'),
	'abates'  => array('Abates',   'cb.kill_count DESC, cb.win DESC'),
	'dano'    => array('Dano',     'cb.damage_done DESC, cb.win DESC'),
);
$ordem = $params->get('ordem');
if (!isset($ordens[$ordem])) $ordem = 'pontos';

try {
	$sth = $server->connection->getStatement(
		"SELECT $bgCols, cb.points, cb.win, cb.lost, cb.tie, cb.kill_count, cb.death_count, cb.damage_done, cb.top_damage
		 $bgFrom AND (cb.win + cb.lost + cb.tie) > 0
		 ORDER BY {$ordens[$ordem][1]} LIMIT $bgLimite");
	$sth->execute();
	$linhas = $sth->fetchAll();
}
catch (Exception $e) {
	error_log('battleground: ' . $e->getMessage());
	$ok = false;
}
