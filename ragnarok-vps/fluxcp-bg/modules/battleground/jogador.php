<?php
/**
 * RagnaVerse: estatisticas de Battleground de um personagem (?id=char_id).
 * Respeita o "showstats" do eBG (jogador que escondeu as estatisticas no jogo) e esconde a equipe.
 * Cura e skills de suporte contam desde a fase 4 do porte (03/12/2026); partidas anteriores ficam com 0.
 */
if (!defined('FLUX_ROOT')) exit;
require __DIR__ . '/comum.inc';

$id     = (int) $params->get('id');
$title  = 'Battleground: jogador';
$p      = null;
$ok     = true;

try {
	$sth = $server->connection->getStatement("SELECT $bgCols, cb.* $bgFrom AND cb.char_id = ? LIMIT 1");
	$sth->execute(array($id));
	$p = $sth->fetch();
}
catch (Exception $e) {
	error_log('battleground/jogador: ' . $e->getMessage());
	$ok = false;
}
if ($p) $title = 'Battleground: ' . $p->name;
