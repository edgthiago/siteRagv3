<?php
if (!defined("FLUX_ROOT")) exit;
// Links de doação do tema. Defina via variáveis de ambiente do servidor web (ver env.example).
return array(
    'pix_key'       => getenv('PIX_KEY')       ?: 'ragna.verse@pix.com',
    'pagseguro_url' => getenv('PAGSEGURO_URL') ?: '',
    'paypal_url'    => getenv('PAYPAL_URL')    ?: '',
    'discord_url'   => getenv('DISCORD_URL')   ?: '',
);
