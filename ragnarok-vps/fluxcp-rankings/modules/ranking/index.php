<?php
// RagnaVerse: /?module=ranking (sem acao) abre o ranking de jogadores.
if (!defined('FLUX_ROOT')) exit;

$this->redirect($this->url('ranking', 'character'));
