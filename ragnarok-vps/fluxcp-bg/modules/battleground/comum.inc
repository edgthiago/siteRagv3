<?php
/**
 * RagnaVerse: partes comuns das paginas de Battleground (ranking geral, por modo e do jogador).
 * Le `char_bg` (estatisticas gravadas pelo char-server do eBG). Nunca mostra conta, IP nem grupo.
 * Personagens da equipe (RankingHideGroupLevel, como nos outros rankings) ficam de fora.
 */
if (!defined('FLUX_ROOT')) exit;

$bgModos  = include __DIR__ . '/modos.inc';
$bgAtivos = file_exists(__DIR__ . '/modos-ativos.inc') ? include __DIR__ . '/modos-ativos.inc' : array();
$bgAtivos = array_values(array_filter((array) $bgAtivos, function ($m) use ($bgModos) { return isset($bgModos[$m]); }));

$bgDb     = $server->charMapDatabase;
$bgGrupos = AccountLevel::getGroupID((int) Flux::config('RankingHideGroupLevel'), '<');
$bgGrupos = implode(',', array_map('intval', $bgGrupos ?: array(0)));
$bgLimite = 50;

// FROM/JOIN/WHERE comuns: so personagens de jogadores (fora a equipe), com guilda opcional
$bgFrom = "FROM $bgDb.`char_bg` cb
	JOIN $bgDb.`char` c ON c.char_id = cb.char_id
	JOIN {$server->loginDatabase}.`login` l ON l.account_id = c.account_id
	LEFT JOIN $bgDb.`guild` g ON g.guild_id = c.guild_id
	WHERE l.group_id IN ($bgGrupos)";
$bgCols = "c.char_id, c.name, c.class, c.base_level, c.guild_id, g.name AS guild_name, g.emblem_len";
