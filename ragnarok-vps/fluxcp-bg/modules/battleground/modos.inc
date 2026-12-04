<?php
/**
 * RagnaVerse: modos da Battleground (Extended Battleground) e as colunas de `char_bg` de cada um.
 * Modulo escrito para o RagnaVerse (nao usa codigo do addon "bgstats" do pacote, que nao pode ser redistribuido).
 *
 * Cada modo: nome, colunas de vitoria/derrota/empate e colunas proprias (coluna => rotulo; rotulos com acento, pois sao texto do site, nao do jogo).
 * Quais modos aparecem no site: modos-ativos.inc (gerado por ragnarok-vps/install-flux-bg.ps1).
 */
if (!defined('FLUX_ROOT')) exit;

return array(
	'td'   => array('nome' => 'Team DeathMatch', 'win' => 'td_wins',   'lost' => 'td_lost',   'tie' => 'td_tie',
	                'extra' => array('td_kills' => 'Abates', 'td_deaths' => 'Mortes')),
	'dom'  => array('nome' => 'Domination',      'win' => 'dom_wins',  'lost' => 'dom_lost',  'tie' => 'dom_tie',
	                'extra' => array('dom_bases' => 'Bases', 'dom_off_kills' => 'Abates no ataque', 'dom_def_kills' => 'Abates na defesa')),
	'ctf'  => array('nome' => 'Capture the Flag', 'win' => 'ctf_wins', 'lost' => 'ctf_lost',  'tie' => 'ctf_tie',
	                'extra' => array('ctf_captured' => 'Bandeiras capturadas', 'ctf_taken' => 'Bandeiras pegas', 'ctf_droped' => 'Bandeiras largadas')),
	'cq'   => array('nome' => 'Conquest',        'win' => 'cq_wins',   'lost' => 'cq_lost',   'tie' => null,
	                'extra' => array('emperium_kill' => 'Emperiums', 'gstone_kill' => 'Pedras Guardiãs', 'barricade_kill' => 'Barricadas')),
	'sc'   => array('nome' => 'Stone Control',   'win' => 'sc_wins',   'lost' => 'sc_lost',   'tie' => 'sc_tie',
	                'extra' => array('sc_captured' => 'Pedras capturadas', 'sc_stole' => 'Pedras roubadas', 'sc_droped' => 'Pedras largadas')),
	'boss' => array('nome' => 'Bossnia',         'win' => 'boss_wins', 'lost' => 'boss_lost', 'tie' => 'boss_tie',
	                'extra' => array('boss_killed' => 'Guardiões derrubados', 'boss_flags' => 'Bandeiras', 'boss_damage' => 'Dano nos guardiões')),
	'ru'   => array('nome' => 'Rush',            'win' => 'ru_wins',   'lost' => 'ru_lost',   'tie' => null,
	                'extra' => array('ru_captures' => 'Castelos tomados')),
	'ti'   => array('nome' => 'Double Inferno',  'win' => 'ti_wins',   'lost' => 'ti_lost',   'tie' => 'ti_tie',
	                'extra' => array('skulls' => 'Caveiras sacrificadas')),
);
