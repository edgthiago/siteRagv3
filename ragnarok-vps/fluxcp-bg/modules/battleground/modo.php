<?php
/**
 * RagnaVerse: ranking de um modo da Battleground (?modo=td, ctf, ...). So quem jogou aquele modo.
 */
if (!defined('FLUX_ROOT')) exit;
require __DIR__ . '/comum.inc';

$chave = (string) $params->get('modo');
if (!in_array($chave, $bgAtivos, true)) {
	$this->redirect($this->url('battleground'));   // modo inexistente ou ainda nao divulgado
}
$modo   = $bgModos[$chave];
$title  = 'Battleground: ' . $modo['nome'];
$linhas = array();
$ok     = true;

// Colunas vem de modos.inc (lista fixa), nunca do usuario
$jogos  = "cb.{$modo['win']} + cb.{$modo['lost']}" . ($modo['tie'] ? " + cb.{$modo['tie']}" : '');
$cols   = array("cb.{$modo['win']} AS v", "cb.{$modo['lost']} AS d", ($modo['tie'] ? "cb.{$modo['tie']}" : '0') . ' AS e');
foreach (array_keys($modo['extra']) as $col) $cols[] = "cb.$col";

$ordens = array('vitorias' => "cb.{$modo['win']} DESC");
foreach (array_keys($modo['extra']) as $col) $ordens[$col] = "cb.$col DESC";
$ordem = $params->get('ordem');
if (!isset($ordens[$ordem])) $ordem = 'vitorias';

try {
	$sth = $server->connection->getStatement(
		"SELECT $bgCols, " . implode(', ', $cols) . "
		 $bgFrom AND ($jogos) > 0
		 ORDER BY {$ordens[$ordem]}, cb.{$modo['win']} DESC, cb.{$modo['lost']} ASC LIMIT $bgLimite");
	$sth->execute();
	$linhas = $sth->fetchAll();
}
catch (Exception $e) {
	error_log('battleground/modo: ' . $e->getMessage());
	$ok = false;
}
