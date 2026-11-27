<?php
if (!defined("FLUX_ROOT")) exit;
// Informações do servidor exibidas na home. VALORES PROVISÓRIOS: ajuste para o seu servidor
// (ou defina as variáveis de ambiente correspondentes).
return array(
    'tipo'          => getenv('RV_TIPO')      ?: 'Pré-Renewal',
    'rate_base'     => getenv('RV_RATE_BASE') ?: '10x',
    'rate_job'      => getenv('RV_RATE_JOB')  ?: '10x',
    'rate_drop'     => getenv('RV_RATE_DROP') ?: '5x',
    'nivel_max'     => getenv('RV_NIVEL_MAX') ?: '99 / 70',
    'episodio'      => getenv('RV_EPISODIO')  ?: '—',
    // Downloads: deixe vazio para mostrar "em breve".
    'download_main' => getenv('RV_DL_MAIN')    ?: '',
    'download_mir1' => getenv('RV_DL_MIRROR1') ?: '',
    'download_mir2' => getenv('RV_DL_MIRROR2') ?: '',
);
