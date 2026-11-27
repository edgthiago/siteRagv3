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
    // Frase principal da home.
    'slogan'        => getenv('RV_SLOGAN')    ?: 'Um Ragnarok equilibrado, com eventos toda semana e uma comunidade ativa.',
    // Diferenciais (título, texto). TEXTOS PROVISÓRIOS: troque pelos do seu servidor.
    'diferenciais'  => array(
        array('Taxas equilibradas', 'Progressão no ritmo certo: nem rápida demais, nem um grind sem fim.'),
        array('Eventos toda semana', 'Guerra do Emperium, PvP e eventos temáticos com recompensas.'),
        array('Comunidade ativa', 'Staff presente, regras claras e suporte para quem está começando.'),
        array('Loja com créditos', 'Apoie o servidor e troque créditos de doação por itens na loja.'),
    ),
    // Próximo evento em destaque.
    'evento_nome'   => 'Guerra do Emperium',
    'evento_texto'  => 'Guildas disputam os castelos todo sábado às 20h. Prepare sua guild e conquiste o domínio.',
    // Links do menu e do rodapé: deixe vazio para esconder.
    'link_wiki'     => getenv('RV_WIKI')    ?: '',
    'link_votar'    => getenv('RV_VOTAR')   ?: '',
    'link_discord'  => getenv('RV_DISCORD') ?: '',
    // Downloads: deixe vazio para mostrar "em breve".
    'download_main' => getenv('RV_DL_MAIN')    ?: '',
    'download_mir1' => getenv('RV_DL_MIRROR1') ?: '',
    'download_mir2' => getenv('RV_DL_MIRROR2') ?: '',
);
