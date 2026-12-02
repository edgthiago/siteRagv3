<?php
/**
 * Configuração de integração com FluxCP e rAthena
 * RagnaVerse - Configurações de produção
 */

/**
 * Lê credenciais de variáveis de ambiente (getenv/$_ENV/$_SERVER) e, como
 * alternativa, de um arquivo KEY=VALUE FORA do repositório. O caminho vem de
 * RAGNAVERSE_SECRETS; padrão: C:\ragnaverse-secrets.txt (Windows) ou
 * /etc/ragnaverse/secrets.env (Linux). Variáveis de ambiente têm prioridade.
 */
if (!function_exists('rv_env')) {
    function rv_secrets_file() {
        static $vars = null;
        if ($vars !== null) return $vars;
        $vars = [];
        $path = getenv('RAGNAVERSE_SECRETS') ?: (DIRECTORY_SEPARATOR === '\\'
            ? 'C:\\ragnaverse-secrets.txt'
            : '/etc/ragnaverse/secrets.env');
        if (is_readable($path)) {
            foreach (file($path, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
                $line = trim($line);
                if ($line === '' || $line[0] === '#' || strpos($line, '=') === false) continue;
                [$k, $v] = explode('=', $line, 2);
                $vars[trim($k)] = trim($v);
            }
        }
        return $vars;
    }

    function rv_env($key, $default = null) {
        $v = getenv($key);
        if ($v === false || $v === '') $v = $_ENV[$key] ?? $_SERVER[$key] ?? null;
        if ($v === null || $v === '') $v = rv_secrets_file()[$key] ?? null;
        return ($v === null || $v === '') ? $default : $v;
    }
}

// Configurações do banco de dados
$config = [
    'db' => [
        'host' => rv_env('DB_HOST', 'localhost'),
        'port' => (int) rv_env('DB_PORT', 3306),
        'username' => rv_env('DB_USER', 'ragnarok'),
        'password' => rv_env('DB_PASS', ''),
        'main_db' => rv_env('DB_MAIN', 'ragnarok'),
        'log_db' => rv_env('DB_LOG', 'log'),
        'char_db' => rv_env('DB_CHAR', 'ragnarok'),
        'charset' => 'utf8mb4'
    ],

    // Configurações do servidor
    'server' => [
        'name' => 'RagnaVerse',
        'url' => rv_env('SERVER_URL', 'https://ragnaverse.tech'),
        'api_key' => rv_env('API_KEY', ''),
        'salt' => rv_env('PASSWORD_SALT', 'RagnaVerse2025'),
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
        'path' => rv_env('FLUXCP_PATH', '/var/www/html/fluxcp'),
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
