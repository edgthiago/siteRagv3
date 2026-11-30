<?php
/**
 * Configuração de integração com FluxCP e rAthena
 * RagnaVerse - Configurações de produção
 */

// Configurações do banco de dados
$config = [
    'db' => [
        'host' => $_ENV['DB_HOST'] ?? 'localhost',
        'port' => $_ENV['DB_PORT'] ?? 3306,
        'username' => $_ENV['DB_USER'] ?? 'ragnarok',
        'password' => $_ENV['DB_PASS'] ?? '',
        'main_db' => $_ENV['DB_MAIN'] ?? 'ragnarok',
        'log_db' => $_ENV['DB_LOG'] ?? 'log',
        'char_db' => $_ENV['DB_CHAR'] ?? 'ragnarok',
        'charset' => 'utf8mb4'
    ],
    
    // Configurações do servidor
    'server' => [
        'name' => 'RagnaVerse',
        'url' => $_ENV['SERVER_URL'] ?? 'https://ragnaverse.tech',
        'api_key' => $_ENV['API_KEY'] ?? '',
        'salt' => $_ENV['PASSWORD_SALT'] ?? 'RagnaVerse2025',
        'timezone' => 'America/Sao_Paulo'
    ],
    
    // Configurações de segurança
    'security' => [
        'session_timeout' => 3600, // 1 hora
        'max_login_attempts' => 5,
        'lockout_duration' => 900, // 15 minutos
        'csrf_protection' => true,
        'force_https' => true
    ],
    
    // Configurações do FluxCP
    'fluxcp' => [
        'path' => $_ENV['FLUXCP_PATH'] ?? '/var/www/html/fluxcp',
        'theme' => 'ragnaverse',
        'enable_registration' => true,
        'enable_donation' => true,
        'enable_ranking' => true
    ]
];

// Configurar timezone
date_default_timezone_set($config['server']['timezone']);

// Configurar codificação
ini_set('default_charset', 'UTF-8');
mb_internal_encoding('UTF-8');

return $config;
?>
